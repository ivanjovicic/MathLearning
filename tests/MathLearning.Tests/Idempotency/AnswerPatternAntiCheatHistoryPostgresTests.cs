using MathLearning.Application.DTOs.AntiCheat;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.AntiCheat;
using MathLearning.Tests.Helpers;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace MathLearning.Tests.Idempotency;

// The adaptive answer path and the sync submit path both call the real anti-cheat service,
// which loads its history with several queries. These run that service against PostgreSQL
// for both sources, so a second concurrent operation on one DbContext would fail the test.
public sealed class AnswerPatternAntiCheatHistoryPostgresTests
{
    [Fact]
    public async Task EvaluateAndTrack_AdaptiveAndSyncSources_LoadHistoryOnPostgres()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        var answeredAt = DateTime.UtcNow;
        var adaptive = new AntiCheatAnswerObservationInput(
            "1",
            "adaptive_session_answer",
            1,
            1,
            1,
            Guid.NewGuid(),
            null,
            null,
            "2",
            true,
            9000,
            0.5,
            answeredAt);
        var sync = new AntiCheatAnswerObservationInput(
            "1",
            "sync_submit_answer",
            1,
            null,
            1,
            Guid.NewGuid(),
            "device-1",
            7,
            "2",
            false,
            9000,
            null,
            answeredAt.AddSeconds(5));

        await using (var batchDb = new ApiDbContext(database.CreateApiOptions()))
        {
            var batch = CreateService(batchDb);
            var results = await batch.EvaluateAndTrackBatchAsync([adaptive, sync]);
            Assert.Equal(2, results.Count);
        }

        await using var syncDb = new ApiDbContext(database.CreateApiOptions());
        var single = await CreateService(syncDb).EvaluateAndTrackAsync(sync);
        Assert.NotNull(single);
    }

    private static AnswerPatternAntiCheatService CreateService(ApiDbContext db)
    {
        return new AnswerPatternAntiCheatService(
            db,
            Options.Create(new AntiCheatOptions()),
            new AntiCheatMlPromptBuilder(),
            NullLogger<AnswerPatternAntiCheatService>.Instance);
    }
}
