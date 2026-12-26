using Hangfire;
using Hangfire.Common;
using Hangfire.States;
using MathLearning.Api;
using MathLearning.Core.Services;
using MathLearning.Application.DTOs.Cosmetics;
using MathLearning.Application.Services;
using MathLearning.Infrastructure.Persistance;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Hosting;
using System.Collections.Concurrent;

namespace MathLearning.Tests.Helpers;

// Each fixture owns a named, memory-only relational database. No migrations or
// external connection strings are used. The keeper holds it alive across scopes.
public sealed class ProgressSqliteWebApplicationFactory : WebApplicationFactory<Program>, IDisposable
{
    private readonly string connectionString;
    private readonly SqliteConnection keeper;
    public ConcurrentDictionary<string, int> RewardCalls { get; } = new();

    public ProgressSqliteWebApplicationFactory()
    {
        connectionString = new SqliteConnectionStringBuilder
        {
            DataSource = $"progress-contract-{Guid.NewGuid():N}",
            Mode = SqliteOpenMode.Memory,
            Cache = SqliteCacheMode.Shared,
            Pooling = false,
            DefaultTimeout = 30
        }.ToString();
        keeper = new SqliteConnection(connectionString);
        keeper.Open();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        Environment.SetEnvironmentVariable("ASPNETCORE_ENVIRONMENT", "Test");
        Environment.SetEnvironmentVariable("DOTNET_ENVIRONMENT", "Test");
        Environment.SetEnvironmentVariable("Database__StartupMode", "Skip");
        builder.UseEnvironment("Test");
        builder.ConfigureTestServices(services =>
        {
            // Catalog publication is outside this progress contract probe.
            services.RemoveAll<ICosmeticRewardService>();
            services.AddSingleton<ICosmeticRewardService>(new RecordingRewards(RewardCalls));
            services.AddAuthentication("Test")
                .AddScheme<AuthenticationSchemeOptions, TestAuthHandler>("Test", _ => { });
            services.RemoveAll<DbContextOptions<ApiDbContext>>();
            services.RemoveAll<ApiDbContext>();
            services.RemoveAll<DbContextOptions<AppDbContext>>();
            services.RemoveAll<AppDbContext>();
            services.AddDbContext<ApiDbContext>(options => options.UseSqlite(connectionString));
            services.AddDbContext<AppDbContext>(options => options.UseInMemoryDatabase($"progress-app-{connectionString.GetHashCode()}"));
            services.RemoveAll<MathLearning.Application.Services.ILeaderboardService>();
            services.RemoveAll<MathLearning.Application.Services.ISchoolLeaderboardService>();
            services.RemoveAll<IRedisLeaderboardService>();
            services.RemoveAll<IBackgroundJobClient>();
            services.AddSingleton<IBackgroundJobClient, FakeBackgroundJobClient>();
            services.AddSingleton<IRedisLeaderboardService, MockRedisLeaderboardService>();
            services.AddSingleton<MathLearning.Application.Services.ILeaderboardService, MockLeaderboardService>();
            services.AddSingleton<MathLearning.Application.Services.ISchoolLeaderboardService, MockLeaderboardService>();
            var keywords = new[] { "IndexMaintenance", "XpReset", "WeaknessAnalysis", "Hangfire", "Outbox" };
            foreach (var item in services.Where(s => s.ServiceType == typeof(IHostedService)).ToArray())
            {
                var name = $"{item.ImplementationType?.Name} {item.ImplementationInstance?.GetType().Name} {item.ImplementationFactory?.Method.DeclaringType?.Name}";
                if (keywords.Any(k => name.Contains(k, StringComparison.OrdinalIgnoreCase))) services.Remove(item);
            }
        });
    }

    protected override IHost CreateHost(IHostBuilder builder)
    {
        var host = base.CreateHost(builder);
        using var scope = host.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        db.Database.EnsureCreated();
        TestDbContextFactory.SeedAsync(db).GetAwaiter().GetResult();
        scope.ServiceProvider.GetRequiredService<AppDbContext>().Database.EnsureCreated();
        return host;
    }

    public new void Dispose()
    {
        base.Dispose();
        keeper.Dispose();
    }

    private sealed class FakeBackgroundJobClient : IBackgroundJobClient
    {
        public string Create(Job job, IState state) => Guid.NewGuid().ToString("N");
        public bool ChangeState(string jobId, IState state, string expectedState) => true;
    }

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
