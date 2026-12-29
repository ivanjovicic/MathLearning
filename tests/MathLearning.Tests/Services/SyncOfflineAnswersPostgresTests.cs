using System.Text.Json;
using MathLearning.Application.DTOs.Sync;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services;
using MathLearning.Infrastructure.Services.AntiCheat;
using MathLearning.Infrastructure.Services.Sync;
using MathLearning.Tests.Helpers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace MathLearning.Tests.Services;

// P0 follow-up: SyncService.UpdateAnalyticsProjectionAsync wrote a QuizAttempt with an empty
// AttemptKey. On PostgreSQL the second offline answer collided on quiz_attempt's unique index.
// This runs two signed offline answers through SyncAsync with the real anti-cheat service.
public sealed class SyncOfflineAnswersPostgresTests
{
    [Fact]
    public async Task SyncAsync_TwoOfflineAnswers_OnPostgresWithRealAntiCheat_AreBothAccepted()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        await using var db = new ApiDbContext(database.CreateApiOptions());
        var service = CreateSyncService(db);

        var register = await service.RegisterDeviceAsync(
            "1",
            new RegisterSyncDeviceRequest("device-1", "Offline phone", "android", "1.0.0"),
            CancellationToken.None);

        var questions = await db.Questions
            .Include(x => x.Options)
            .OrderBy(x => x.Id)
            .Take(2)
            .ToListAsync();
        Assert.Equal(2, questions.Count);

        var operations = questions
            .Select((question, index) =>
            {
                var correctAnswer = question.Options.First(x => x.IsCorrect).Text;
                var payload = JsonSerializer.SerializeToElement(new SubmitAnswerSyncPayloadDto(
                    "offline-session-1",
                    question.Id,
                    correctAnswer,
                    8,
                    DateTime.UtcNow.AddSeconds(index)));

                var operation = new SyncOperationDto(
                    Guid.NewGuid(),
                    "device-1",
                    "1",
                    index + 1,
                    "submit_answer",
                    DateTime.UtcNow,
                    payload,
                    null);

                return operation with
                {
                    Signature = SyncService.BuildOperationSignature(register.DeviceSecret, operation)
                };
            })
            .ToList();

        var response = await service.SyncAsync(
            "1",
            new SyncRequestDto("device-1", 0, operations),
            CancellationToken.None);

        Assert.Equal(2, response.AcknowledgedOperations.Count);
        Assert.All(response.AcknowledgedOperations, ack => Assert.Equal("Accepted", ack.Status));
        Assert.Equal(2, await db.UserAnswers.CountAsync());
        Assert.Equal(2, await db.QuizAttempts.CountAsync());
    }

    private static SyncService CreateSyncService(ApiDbContext db)
    {
        var xpTrackingService = new XpTrackingService(
            db,
            Options.Create(new XpTrackingOptions()),
            NullLogger<XpTrackingService>.Instance,
            null);

        return new SyncService(
            db,
            xpTrackingService,
            new AnswerPatternAntiCheatService(
                db,
                Options.Create(new AntiCheatOptions()),
                new AntiCheatMlPromptBuilder(),
                NullLogger<AnswerPatternAntiCheatService>.Instance),
            Options.Create(new SyncOptions
            {
                RequireOperationSignatures = true,
                MaxOperationsPerBatch = 100,
                MaxBatchSize = 100,
                MaxServerEventsPerSync = 100,
                MaxProcessingRetries = 3,
                DefaultQuestionBundleSize = 50
            }),
            new SyncMetricsService(),
            NullLogger<SyncService>.Instance);
    }
}
