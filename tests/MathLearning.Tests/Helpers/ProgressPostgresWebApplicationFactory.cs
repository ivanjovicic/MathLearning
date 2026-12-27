using MathLearning.Api;
using MathLearning.Application.DTOs.Cosmetics;
using MathLearning.Application.Services;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using System.Collections.Concurrent;

namespace MathLearning.Tests.Helpers;

// Owns a uniquely named PostgreSQL database through PostgresTestDatabase.
public sealed class ProgressPostgresWebApplicationFactory
    : PostgresWebApplicationFactory<Program>, IAsyncLifetime
{
    public ConcurrentDictionary<string, int> RewardCalls { get; } = new();

    public ProgressPostgresWebApplicationFactory()
        : base(PostgresTestDatabase.CreateAsync().GetAwaiter().GetResult()) { }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ICosmeticRewardService>();
            services.AddSingleton<ICosmeticRewardService>(new RecordingRewards(RewardCalls));
        });
    }

    Task IAsyncLifetime.InitializeAsync() => Task.CompletedTask;

    async Task IAsyncLifetime.DisposeAsync() => await base.DisposeAsync();

    private sealed class RecordingRewards(ConcurrentDictionary<string, int> calls) : ICosmeticRewardService
    {
        public Task<IReadOnlyList<CosmeticUnlockResultDto>> ProcessProgressRewardsAsync(string userId, CancellationToken ct)
        {
            calls.AddOrUpdate(userId, 1, (_, count) => count + 1);
            return Task.FromResult<IReadOnlyList<CosmeticUnlockResultDto>>([]);
        }

        public Task<IReadOnlyList<CosmeticUnlockResultDto>> ProcessRewardSourceAsync(CosmeticRewardSourceRequest request, CancellationToken ct)
            => throw new NotSupportedException();

        public Task<ClaimRewardTrackTierResponse> ClaimRewardTrackTierAsync(string userId, ClaimRewardTrackTierRequest request, CancellationToken ct)
            => throw new NotSupportedException();
    }
}
