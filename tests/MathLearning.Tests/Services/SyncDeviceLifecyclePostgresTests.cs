using MathLearning.Application.DTOs.Sync;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.Sync;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.Logging;
using System.Collections.Concurrent;

namespace MathLearning.Tests.Services;

public sealed class SyncDeviceLifecyclePostgresTests
{
    private static readonly RegisterSyncDeviceRequest Request = new("lifecycle-device", "Phone", "android", "1");

    private static async Task<PostgresTestDatabase> CreateDatabaseAsync()
    {
        var database = await PostgresTestDatabase.CreateAsync();
        try
        {
            await database.MigrateApiAsync();
            await using var db = new ApiDbContext(database.CreateApiOptions());
            db.Users.AddRange(new IdentityUser { Id = "1", UserName = "synthetic1" },
                new IdentityUser { Id = "2", UserName = "synthetic2" });
            await db.SaveChangesAsync();
            return database;
        }
        catch
        {
            await database.DisposeAsync();
            throw;
        }
    }

    [Theory]
    [InlineData("1", "device_already_registered")]
    [InlineData("2", "device_id_unavailable")]
    public async Task ConcurrentRegistration_HasOneOwnerAndOneCredential(string secondUser, string expectedError)
    {
        await using var database = await CreateDatabaseAsync();
        var interceptor = new RegistrationBarrier();
        async Task<(RegisterSyncDeviceResponse? Response, string? Error)> Register(string user)
        {
            var options = new DbContextOptionsBuilder<ApiDbContext>(database.CreateApiOptions())
                .AddInterceptors(interceptor).Options;
            await using var db = new ApiDbContext(options);
            var service = SyncServiceTests.CreateSyncService(db, true);
            try { return (await service.RegisterDeviceAsync(user, Request, default), null); }
            catch (SyncDeviceLifecycleException ex) { return (null, ex.ErrorCode); }
        }
        var first = Register("1");
        var second = Register(secondUser);
        var results = await Task.WhenAll(first, second);
        var winner = Assert.Single(results, x => x.Response is not null).Response!;
        Assert.Equal(expectedError, Assert.Single(results, x => x.Error is not null).Error);
        await using var verify = new ApiDbContext(database.CreateApiOptions());
        var device = await verify.SyncDevices.SingleAsync();
        Assert.Equal(winner.DeviceSecret, device.SecretKey);
        Assert.Equal(results[0].Response is null ? secondUser : "1", device.UserId);
        Assert.Equal(1, await verify.DeviceSyncStates.CountAsync());
    }

    private sealed class RegistrationBarrier : SaveChangesInterceptor
    {
        private int arrivals;
        private readonly TaskCompletionSource ready = new(TaskCreationOptions.RunContinuationsAsynchronously);
        public override async ValueTask<InterceptionResult<int>> SavingChangesAsync(
            DbContextEventData eventData, InterceptionResult<int> result, CancellationToken cancellationToken = default)
        {
            if (Interlocked.Increment(ref arrivals) == 2) ready.TrySetResult();
            await ready.Task.WaitAsync(TimeSpan.FromSeconds(30), cancellationToken);
            return result;
        }
    }

    [Fact]
    public async Task LostResponse_RequiresExplicitVersionedReplacement_WithoutRotatingOnRetry()
    {
        await using var database = await CreateDatabaseAsync();
        var logs = new ConcurrentQueue<string>();
        var options = new DbContextOptionsBuilder<ApiDbContext>(database.CreateApiOptions())
            .LogTo(logs.Enqueue, LogLevel.Information).Options;
        await using var db = new ApiDbContext(options);
        var service = SyncServiceTests.CreateSyncService(db, true);
        var first = await service.RegisterDeviceAsync("1", Request, default);
        db.ChangeTracker.Clear();
        var retry = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("1", Request, default));
        Assert.Equal("device_already_registered", retry.ErrorCode);
        Assert.NotNull(retry.CredentialVersion);
        var stored = await db.SyncDevices.AsNoTracking().SingleAsync();
        Assert.Equal(first.DeviceSecret, stored.SecretKey);
        var replace = new ReplaceSyncDeviceCredentialRequest(Request.DeviceId, retry.CredentialVersion);
        var replacement = await service.ReplaceDeviceCredentialAsync("1", Request.DeviceId, replace, default);
        Assert.NotEqual(first.DeviceSecret, replacement.DeviceSecret);
        var stale = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() =>
            service.ReplaceDeviceCredentialAsync("1", Request.DeviceId, replace, default));
        Assert.Equal("credential_version_conflict", stale.ErrorCode);
        Assert.Equal(replacement.DeviceSecret, (await db.SyncDevices.AsNoTracking().SingleAsync()).SecretKey);
        Assert.Equal(1, await db.DeviceSyncStates.CountAsync());
        var logText = string.Join("\n", logs);
        Assert.DoesNotContain(first.DeviceSecret, logText);
        Assert.DoesNotContain(replacement.DeviceSecret, logText);

        var current = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("1", Request, default));
        async Task<bool> Replace()
        {
            await using var context = new ApiDbContext(database.CreateApiOptions());
            try
            {
                await SyncServiceTests.CreateSyncService(context, true).ReplaceDeviceCredentialAsync(
                    "1", Request.DeviceId, new(Request.DeviceId, current.CredentialVersion), default);
                return true;
            }
            catch (SyncDeviceLifecycleException ex) when (ex.ErrorCode == "credential_version_conflict") { return false; }
        }
        var outcomes = await Task.WhenAll(Replace(), Replace());
        Assert.Single(outcomes, x => x);
        Assert.Single(outcomes, x => !x);
    }

    [Fact]
    public async Task RevokedForeignAndRemovedAccounts_CannotRegisterOrReplace()
    {
        await using var database = await CreateDatabaseAsync();
        await using var db = new ApiDbContext(database.CreateApiOptions());
        var service = SyncServiceTests.CreateSyncService(db, true);
        var first = await service.RegisterDeviceAsync("1", Request, default);
        var foreign = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("2", Request, default));
        Assert.Equal("device_id_unavailable", foreign.ErrorCode);
        Assert.Null(foreign.CredentialVersion);
        var denied = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.ReplaceDeviceCredentialAsync(
            "2", Request.DeviceId, new(Request.DeviceId, new string('a', 64)), default));
        Assert.Equal("device_not_found", denied.ErrorCode);
        var retry = await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("1", Request, default));
        var device = await db.SyncDevices.SingleAsync();
        device.Status = SyncDeviceStatuses.Revoked;
        await db.SaveChangesAsync();
        Assert.Equal("device_revoked", (await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("1", Request, default))).ErrorCode);
        Assert.Equal("device_revoked", (await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.ReplaceDeviceCredentialAsync(
            "1", Request.DeviceId, new(Request.DeviceId, retry.CredentialVersion), default))).ErrorCode);
        Assert.Equal(first.DeviceSecret, (await db.SyncDevices.AsNoTracking().SingleAsync()).SecretKey);
        Assert.Equal(SyncDeviceStatuses.Revoked, (await db.SyncDevices.AsNoTracking().SingleAsync()).Status);
        var user = await db.Users.SingleAsync(x => x.Id == "1");
        db.Users.Remove(user);
        await db.SaveChangesAsync();
        Assert.Equal("account_unavailable", (await Assert.ThrowsAsync<SyncDeviceLifecycleException>(() => service.RegisterDeviceAsync("1", Request, default))).ErrorCode);
        var newInstall = await service.RegisterDeviceAsync("2", Request with { DeviceId = "synthetic-new-install" }, default);
        Assert.NotEqual(first.DeviceSecret, newInstall.DeviceSecret);
        Assert.Equal(2, await db.SyncDevices.CountAsync());
    }
}
