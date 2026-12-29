using MathLearning.Api.Endpoints;
using MathLearning.Api.Services;
using MathLearning.Application.DTOs.AntiCheat;
using MathLearning.Application.DTOs.Common;
using MathLearning.Application.DTOs.Practice;
using MathLearning.Application.Services;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.AntiCheat;
using MathLearning.Tests.Helpers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace MathLearning.Tests.Idempotency;

// Practice answers on PostgreSQL with the REAL anti-cheat service (not NoOp).
// Regression for: LoadHistoryAsync ran three EF queries on one DbContext via
// Task.WhenAll, which failed on PostgreSQL and was mapped to HTTP 409.
public sealed class PracticeAnswerAntiCheatPostgresTests
{
    [Fact]
    public async Task StartAnswerNextComplete_WithRealAntiCheat_OnPostgres_Succeeds()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        Guid sessionId;
        int firstQuestionId;
        SubmitPracticeAnswerResponse firstAnswer;

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var sut = BuildService(db);
            var start = await sut.StartSessionAsync("1", BuildStartRequest(), CancellationToken.None);
            Assert.NotNull(start.Question);
            sessionId = start.SessionId;
            firstQuestionId = start.Question!.Id;

            var correct = await GetOptionIdAsync(db, firstQuestionId, isCorrect: true);
            firstAnswer = await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(firstQuestionId, correct.ToString(), 12000),
                CancellationToken.None);
        }

        Assert.True(firstAnswer.IsCorrect);
        Assert.NotNull(firstAnswer.NextQuestion);
        Assert.NotEqual(firstQuestionId, firstAnswer.NextQuestion!.Id);

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var sut = BuildService(db);
            var complete = await sut.CompleteSessionAsync("1", sessionId, CancellationToken.None);
            Assert.NotNull(complete);
        }

        await using var verification = new ApiDbContext(database.CreateApiOptions());
        Assert.Equal(1, await verification.PracticeSessionItems.CountAsync(x =>
            x.SessionId == sessionId && x.AnsweredAt != null));
    }

    [Fact]
    public async Task ReplayOfSameAnswer_OnPostgres_ReturnsSettledResponse_WithoutError()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        Guid sessionId;
        int questionId;
        int correct;
        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var start = await BuildService(db).StartSessionAsync("1", BuildStartRequest(), CancellationToken.None);
            sessionId = start.SessionId;
            questionId = start.Question!.Id;
            correct = await GetOptionIdAsync(db, questionId, isCorrect: true);
        }

        var request = new SubmitPracticeAnswerRequest(questionId, correct.ToString(), 12000);

        SubmitPracticeAnswerResponse first;
        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            first = await BuildService(db).SubmitAnswerAsync("1", sessionId, request, CancellationToken.None);
        }

        SubmitPracticeAnswerResponse replay;
        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            replay = await BuildService(db).SubmitAnswerAsync("1", sessionId, request, CancellationToken.None);
        }

        Assert.Equal(first.IsCorrect, replay.IsCorrect);
        Assert.Equal(first.NextQuestion?.Id, replay.NextQuestion?.Id);
        Assert.Equal(first.XpEarned, replay.XpEarned);
    }

    [Fact]
    public async Task SameItemDifferentPayload_OnPostgres_IsRealConflict_Returns409Code()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        Guid sessionId;
        int questionId;
        int correct;
        int wrong;
        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var start = await BuildService(db).StartSessionAsync("1", BuildStartRequest(), CancellationToken.None);
            sessionId = start.SessionId;
            questionId = start.Question!.Id;
            correct = await GetOptionIdAsync(db, questionId, isCorrect: true);
            wrong = await GetOptionIdAsync(db, questionId, isCorrect: false);
        }

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            await BuildService(db).SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correct.ToString(), 12000),
                CancellationToken.None);
        }

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var ex = await Assert.ThrowsAnyAsync<Exception>(() => BuildService(db).SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, wrong.ToString(), 9000),
                CancellationToken.None));

            Assert.IsType<PracticeSessionConflictException>(ex);

            var mapped = PracticeSessionEndpoints.MapError<SubmitPracticeAnswerResponse>(
                ex,
                NullLogger.Instance);
            Assert.Equal("CONFLICT", mapped.ErrorCode);
        }
    }

    [Fact]
    public void MapError_UnexpectedInvalidOperation_IsInternalError_NotConflict()
    {
        var mapped = PracticeSessionEndpoints.MapError<SubmitPracticeAnswerResponse>(
            new InvalidOperationException("A second operation was started on this context instance."),
            NullLogger.Instance);

        Assert.Equal("INTERNAL_ERROR", mapped.ErrorCode);
        Assert.Equal("Practice session request failed.", mapped.Error);
    }

    [Fact]
    public void MapError_KnownDomainConflict_IsConflict()
    {
        var mapped = PracticeSessionEndpoints.MapError<SubmitPracticeAnswerResponse>(
            new PracticeSessionConflictException("Practice session is not active."),
            NullLogger.Instance);

        Assert.Equal("CONFLICT", mapped.ErrorCode);
    }

    [Fact]
    public async Task AntiCheat_LoadHistory_ReadsAllThreeSources_OnPostgres()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        await using var db = new ApiDbContext(database.CreateApiOptions());
        var antiCheat = new AnswerPatternAntiCheatService(
            db,
            Options.Create(new AntiCheatOptions()),
            new AntiCheatMlPromptBuilder(),
            NullLogger<AnswerPatternAntiCheatService>.Instance);

        // Empty history for a new user: the call must complete without a PostgreSQL
        // "second operation on this context" failure.
        var result = await antiCheat.EvaluateAndTrackAsync(
            new AntiCheatAnswerObservationInput(
                "anticheat-user-1",
                "adaptive_answer",
                1,
                1,
                1,
                null,
                "device-1",
                1,
                "A",
                true,
                3000,
                0.5d,
                DateTime.UtcNow),
            CancellationToken.None);

        Assert.NotNull(result);
    }

    private static StartPracticeSessionRequest BuildStartRequest() =>
        new(
            UserId: null,
            SkillNodeId: "fractions_basics",
            TopicId: 1,
            SubtopicId: 1,
            TargetQuestions: 2,
            PreferredDifficulty: "medium");

    private static async Task<int> GetOptionIdAsync(ApiDbContext db, int questionId, bool isCorrect)
    {
        var question = await db.Questions
            .Include(x => x.Options)
            .FirstAsync(x => x.Id == questionId);
        return question.Options.First(x => x.IsCorrect == isCorrect).Id;
    }

    private static PracticeSessionService BuildService(ApiDbContext db)
    {
        var bkt = new BktService(new MemoryCache(new MemoryCacheOptions()));
        var analyticsUpdater = new PracticeAnalyticsUpdater(
            db,
            new NoopWeaknessScheduler(),
            NullLogger<PracticeAnalyticsUpdater>.Instance);
        var adaptiveAnalytics = new AdaptiveAnalyticsService(NullLogger<AdaptiveAnalyticsService>.Instance);
        var antiCheat = new AnswerPatternAntiCheatService(
            db,
            Options.Create(new AntiCheatOptions()),
            new AntiCheatMlPromptBuilder(),
            NullLogger<AnswerPatternAntiCheatService>.Instance);

        return new PracticeSessionService(
            db,
            new EfQuestionSelector(db),
            bkt,
            analyticsUpdater,
            adaptiveAnalytics,
            antiCheat,
            NullLogger<PracticeSessionService>.Instance);
    }

    private sealed class NoopWeaknessScheduler : IWeaknessAnalysisScheduler
    {
        public bool Enqueue(Guid userId) => true;
    }
}
