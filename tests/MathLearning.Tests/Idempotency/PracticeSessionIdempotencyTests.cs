using System.Text.Json;
using Hangfire;
using Hangfire.Common;
using Hangfire.States;
using MathLearning.Api.Services;
using MathLearning.Application.DTOs.Practice;
using MathLearning.Application.Helpers;
using MathLearning.Application.Services;
using MathLearning.Domain.Entities;
using MathLearning.Domain.Events;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.AntiCheat;
using MathLearning.Infrastructure.Services.Idempotency;
using MathLearning.Tests.Helpers;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;
using Microsoft.Extensions.Logging.Abstractions;

namespace MathLearning.Tests.Idempotency;

public sealed class PracticeSessionIdempotencyTests
{
    [Fact]
    public async Task StartSessionAsync_UnkeyedRetry_CreatesDistinctSessions()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        var request = new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium");
        Guid firstId;
        Guid secondId;

        await using (var db = database.CreateContext())
        {
            firstId = (await BuildService(db, scheduler).StartSessionAsync("1", request)).SessionId;
        }

        await using (var db = database.CreateContext())
        {
            secondId = (await BuildService(db, scheduler).StartSessionAsync("1", request)).SessionId;
        }

        Assert.NotEqual(firstId, secondId);
        await using var verification = database.CreateContext();
        Assert.Equal(2, await verification.PracticeSessions.CountAsync(x => x.UserId == "1"));
        Assert.Empty(await verification.Outbox.ToListAsync());
    }

    [Fact]
    public async Task SubmitAnswerAsync_DuplicateReplay_ReturnsSettledSnapshot_AndSkipsDuplicateWrites()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();

        Guid sessionId;
        int questionId;
        SubmitPracticeAnswerResponse first;
        SubmitPracticeAnswerResponse replay;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 2,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);

            sessionId = start.SessionId;
            questionId = start.Question!.Id;

            var correctOption = await GetCorrectOptionIdAsync(db, questionId);
            first = await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 12000),
                CancellationToken.None);
        }

        await using (var replayDb = database.CreateContext())
        {
            var sut = BuildService(replayDb, scheduler);
            var correctOption = await GetCorrectOptionIdAsync(replayDb, questionId);
            replay = await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 12000),
                CancellationToken.None);
        }

        Assert.Equal(
            IdempotencyPayloadCanonicalizer.CanonicalizeToJson(first),
            IdempotencyPayloadCanonicalizer.CanonicalizeToJson(replay));

        await using var verification = database.CreateContext();
        Assert.Equal(1, await verification.QuizAttempts.CountAsync());
        Assert.Equal(2, await verification.PracticeSessionItems.CountAsync(x => x.SessionId == sessionId));

        var settledItem = await verification.PracticeSessionItems.SingleAsync(x =>
            x.SessionId == sessionId && x.QuestionId == questionId);
        Assert.False(string.IsNullOrWhiteSpace(settledItem.SubmissionFingerprintJson));
        Assert.False(string.IsNullOrWhiteSpace(settledItem.SettledResponseJson));
    }

    [Fact]
    public async Task SubmitAnswerAsync_SameItemDifferentPayload_ReturnsConflict()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();

        Guid sessionId;
        int questionId;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 2,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);
            sessionId = start.SessionId;
            questionId = start.Question!.Id;

            var correctOption = await GetCorrectOptionIdAsync(db, questionId);
            await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 12000),
                CancellationToken.None);
        }

        await using var replayDb = database.CreateContext();
        var replaySut = BuildService(replayDb, scheduler);
        var wrongOption = await GetWrongOptionIdAsync(replayDb, questionId);

        var conflict = await Assert.ThrowsAsync<PracticeSessionConflictException>(() =>
            replaySut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, wrongOption.ToString(), 12000),
                CancellationToken.None));

        Assert.Contains("different payload", conflict.Message, StringComparison.OrdinalIgnoreCase);

        await using var verification = database.CreateContext();
        Assert.Equal(1, await verification.QuizAttempts.CountAsync());
        Assert.Equal(2, await verification.PracticeSessionItems.CountAsync(x => x.SessionId == sessionId));
    }

    [Fact]
    public async Task CompleteSessionAsync_ConcurrentDuplicates_SettleOnce_AndCreateOneOutboxIntent()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        var scheduler = new FakeWeaknessScheduler();

        Guid sessionId;
        int questionId;

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 1,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);

            sessionId = start.SessionId;
            questionId = start.Question!.Id;

            var correctOption = await GetCorrectOptionIdAsync(db, questionId);
            var answer = await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 12000),
                CancellationToken.None);

            Assert.True(answer.IsCorrect);
        }

        await using var firstDb = new ApiDbContext(database.CreateApiOptions());
        await using var secondDb = new ApiDbContext(database.CreateApiOptions());
        var firstSut = BuildService(firstDb, scheduler);
        var secondSut = BuildService(secondDb, scheduler);

        var firstTask = firstSut.CompleteSessionAsync("1", sessionId, CancellationToken.None);
        var secondTask = secondSut.CompleteSessionAsync("1", sessionId, CancellationToken.None);
        var results = await Task.WhenAll(firstTask, secondTask);

        Assert.Equal(
            IdempotencyPayloadCanonicalizer.CanonicalizeToJson(results[0]),
            IdempotencyPayloadCanonicalizer.CanonicalizeToJson(results[1]));
        await using var verification = new ApiDbContext(database.CreateApiOptions());
        Assert.Equal(1, await verification.UserDailyStats.CountAsync(x => x.UserId == "1"));

        var storedSession = await verification.PracticeSessions.SingleAsync(x => x.Id == sessionId);
        Assert.Equal("Completed", storedSession.Status);
        Assert.False(string.IsNullOrWhiteSpace(storedSession.CompletionResponseJson));
        Assert.Equal(sessionId, (await verification.Outbox.SingleAsync()).Id);
    }

    [Fact]
    public async Task CompleteSessionAsync_PersistsOneSessionKeyedDispatchIntent_AndReplayDoesNotDuplicateIt()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        Guid sessionId;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 2,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            sessionId = start.SessionId;
            await sut.CompleteSessionAsync("1", sessionId, CancellationToken.None);
        }

        await using (var replayDb = database.CreateContext())
        {
            var sut = BuildService(replayDb, scheduler);
            await sut.CompleteSessionAsync("1", sessionId, CancellationToken.None);
        }

        await using var verification = database.CreateContext();
        var intent = await verification.Outbox.SingleAsync();
        Assert.Equal(sessionId, intent.Id);
        Assert.Contains("PracticeSessionCompleted", intent.Type, StringComparison.Ordinal);
        using var payload = JsonDocument.Parse(intent.PayloadJson);
        Assert.Equal(sessionId, payload.RootElement.GetProperty("SessionId").GetGuid());
        Assert.Null(intent.ProcessedUtc);
        Assert.Equal(1, await verification.UserDailyStats.CountAsync(x => x.UserId == "1"));

        var handlerJobs = new RecordingBackgroundJobClient();
        var jobs = CreatePracticeBackgroundJobs(verification, handlerJobs, scheduler);
        var handler = new PracticeSessionCompletedHandler(jobs);
        var restoredType = Type.GetType(intent.Type, throwOnError: true)!;
        var restoredEvent = Assert.IsType<PracticeSessionCompleted>(JsonSerializer.Deserialize(intent.PayloadJson, restoredType));
        await handler.Handle(restoredEvent, CancellationToken.None);
        Assert.Equal(3, handlerJobs.EnqueueCount);
        Assert.All(handlerJobs.Jobs, job => Assert.Equal(sessionId, job.Args[1]));
    }

    [Fact]
    public async Task CompleteSessionAsync_CancellationBeforeCommit_RollsBackCompletionAndOutboxIntent()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        Guid sessionId;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 1, "medium"),
                CancellationToken.None);
            sessionId = start.SessionId;
        }

        using var cancellation = new CancellationTokenSource();
        var interceptor = new CancelAfterSaveInterceptor(cancellation);
        await using (var db = database.CreateContext(interceptor))
        {
            var sut = BuildService(db, scheduler);
            await Assert.ThrowsAnyAsync<OperationCanceledException>(() =>
                sut.CompleteSessionAsync("1", sessionId, cancellation.Token));
        }

        await using var verification = database.CreateContext();
        var storedSession = await verification.PracticeSessions.SingleAsync(x => x.Id == sessionId);
        Assert.Equal("Active", storedSession.Status);
        Assert.Null(storedSession.CompletionResponseJson);
        Assert.Empty(await verification.Outbox.ToListAsync());
        Assert.Empty(await verification.UserDailyStats.Where(x => x.UserId == "1").ToListAsync());
    }

    [Fact]
    public async Task CompleteSessionAsync_WrongUserCannotCreateCompletionIntent()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        Guid sessionId;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 1, "medium"),
                CancellationToken.None);
            sessionId = start.SessionId;
        }

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            await Assert.ThrowsAsync<KeyNotFoundException>(() =>
                sut.CompleteSessionAsync("2", sessionId, CancellationToken.None));
        }

        await using var verification = database.CreateContext();
        Assert.Equal("Active", (await verification.PracticeSessions.SingleAsync(x => x.Id == sessionId)).Status);
        Assert.Empty(await verification.Outbox.ToListAsync());
    }

    [Fact]
    public async Task PracticeCompletionDispatch_PartialFailureCanRetryWithStableSessionWorkIdentity()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        await using var db = database.CreateContext();
        var scheduler = new FakeWeaknessScheduler();
        var sessionId = Guid.NewGuid();
        var eventRecord = new PracticeSessionCompleted("1", sessionId) { Id = sessionId };

        var failingClient = new RecordingBackgroundJobClient(failOnCall: 2);
        var failingHandler = new PracticeSessionCompletedHandler(
            CreatePracticeBackgroundJobs(db, failingClient, scheduler));
        await Assert.ThrowsAsync<InvalidOperationException>(() =>
            failingHandler.Handle(eventRecord, CancellationToken.None));
        var partiallyAccepted = Assert.Single(failingClient.Jobs);

        var retryClient = new RecordingBackgroundJobClient();
        var retryHandler = new PracticeSessionCompletedHandler(
            CreatePracticeBackgroundJobs(db, retryClient, scheduler));
        await retryHandler.Handle(eventRecord, CancellationToken.None);

        Assert.Equal(3, retryClient.EnqueueCount);
        Assert.Equal(partiallyAccepted.Method.Name, retryClient.Jobs[0].Method.Name);
        Assert.All(retryClient.Jobs, job =>
        {
            Assert.Equal("1", job.Args[0]);
            Assert.Equal(sessionId, job.Args[1]);
        });
    }

    [Fact]
    public async Task CompletionIntent_AfterContextRestart_DuplicateDispatchKeepsIdentityWithoutResettlement()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        Guid sessionId;
        string settledResponse;

        await using (var db = database.CreateContext())
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync("1", new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium"));
            sessionId = start.SessionId;
            var result = await sut.CompleteSessionAsync("1", sessionId);
            settledResponse = IdempotencyPayloadCanonicalizer.CanonicalizeToJson(result);
        }

        // A worker can publish successfully and stop before marking the outbox row processed.
        await using var restarted = database.CreateContext();
        var intent = await restarted.Outbox.SingleAsync();
        Assert.Equal(sessionId, intent.Id);
        Assert.Null(intent.ProcessedUtc);
        var ev = Assert.IsType<PracticeSessionCompleted>(JsonSerializer.Deserialize<PracticeSessionCompleted>(intent.PayloadJson));
        var client = new RecordingBackgroundJobClient();
        var handler = new PracticeSessionCompletedHandler(CreatePracticeBackgroundJobs(restarted, client, scheduler));
        await handler.Handle(ev, CancellationToken.None);
        await handler.Handle(ev, CancellationToken.None);

        Assert.Equal(6, client.EnqueueCount);
        Assert.All(client.Jobs, job =>
        {
            Assert.Equal("1", job.Args[0]);
            Assert.Equal(sessionId, job.Args[1]);
        });
        Assert.Equal(client.Jobs.Take(3).Select(x => x.Method.Name), client.Jobs.Skip(3).Select(x => x.Method.Name));
        Assert.Equal(settledResponse, (await restarted.PracticeSessions.SingleAsync(x => x.Id == sessionId)).CompletionResponseJson);
        Assert.Equal(1, await restarted.UserDailyStats.CountAsync(x => x.UserId == "1"));
        Assert.Single(await restarted.Outbox.ToListAsync());
    }

    [Fact]
    public async Task PracticeCompletionDispatch_DisabledBackgroundClientDoesNotReportAcceptedWork()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        await using var db = database.CreateContext();
        var scheduler = new FakeWeaknessScheduler();
        var disabledClient = new DisabledBackgroundJobClient(NullLogger<DisabledBackgroundJobClient>.Instance);
        var handler = new PracticeSessionCompletedHandler(
            CreatePracticeBackgroundJobs(db, disabledClient, scheduler));
        var sessionId = Guid.NewGuid();

        await Assert.ThrowsAsync<InvalidOperationException>(() =>
            handler.Handle(new PracticeSessionCompleted("1", sessionId) { Id = sessionId }, CancellationToken.None));
    }

    [Fact]
    public async Task SubmitAnswerAsync_ConcurrentIdenticalSubmissions_SettleOnce()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        var scheduler = new FakeWeaknessScheduler();

        Guid sessionId;
        int questionId;
        string correctOption;

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 2,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);

            sessionId = start.SessionId;
            questionId = start.Question!.Id;
            correctOption = (await GetCorrectOptionIdAsync(db, questionId)).ToString();
        }

        var startGate = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var tasks = Enumerable.Range(0, 20)
            .Select(async _ =>
            {
                await startGate.Task;
                await using var db = new ApiDbContext(database.CreateApiOptions());
                var sut = BuildService(db, scheduler);
                return await sut.SubmitAnswerAsync(
                    "1",
                    sessionId,
                    new SubmitPracticeAnswerRequest(questionId, correctOption, 12000),
                    CancellationToken.None);
            })
            .ToArray();

        startGate.SetResult();
        var results = await Task.WhenAll(tasks);

        var settledResponse = JsonSerializer.Serialize(results.First(), new JsonSerializerOptions(JsonSerializerDefaults.Web));
        Assert.All(results, result =>
        {
            Assert.Equal(settledResponse, JsonSerializer.Serialize(result, new JsonSerializerOptions(JsonSerializerDefaults.Web)));
        });

        await using var verification = new ApiDbContext(database.CreateApiOptions());
        Assert.Equal(1, await verification.QuizAttempts.CountAsync(x => x.QuizId == sessionId));
        Assert.Equal(2, await verification.PracticeSessionItems.CountAsync(x => x.SessionId == sessionId));

        var settledItem = await verification.PracticeSessionItems.SingleAsync(x =>
            x.SessionId == sessionId && x.QuestionId == questionId);
        Assert.False(string.IsNullOrWhiteSpace(settledItem.SubmissionFingerprintJson));
        Assert.False(string.IsNullOrWhiteSpace(settledItem.SettledResponseJson));
    }

    [Fact]
    public async Task SubmitAnswerAsync_RealAntiCheatOnPostgres_SecondAnswerAfterNextQuestionSettles()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await database.MigrateApiAsync();
        await database.SeedApiAsync();

        var scheduler = new FakeWeaknessScheduler();
        Guid sessionId;
        SubmitPracticeAnswerResponse first;

        await using (var db = new ApiDbContext(database.CreateApiOptions()))
        {
            var sut = BuildService(db, scheduler, CreateRealAntiCheat(db));
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);
            sessionId = start.SessionId;
            var questionId = start.Question!.Id;
            var correctOption = await GetCorrectOptionIdAsync(db, questionId);
            first = await sut.SubmitAnswerAsync(
                "1",
                sessionId,
                new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 12000),
                CancellationToken.None);
        }

        Assert.NotNull(first.NextQuestion);
        var nextQuestionId = first.NextQuestion!.Id;

        await using var secondDb = new ApiDbContext(database.CreateApiOptions());
        var secondSut = BuildService(secondDb, scheduler, CreateRealAntiCheat(secondDb));
        var nextCorrectOption = await GetCorrectOptionIdAsync(secondDb, nextQuestionId);
        var second = await secondSut.SubmitAnswerAsync(
            "1",
            sessionId,
            new SubmitPracticeAnswerRequest(nextQuestionId, nextCorrectOption.ToString(), 12000),
            CancellationToken.None);

        Assert.True(second.IsCorrect);
    }

    [Fact]
    public async Task SubmitAnswerAsync_CancellationBeforeCommit_RollsBackAllMutations()
    {
        await using var database = await SqliteFileTestDatabase.CreateAsync();
        var scheduler = new FakeWeaknessScheduler();
        using var cancellation = new CancellationTokenSource();
        var interceptor = new CancelAfterSaveInterceptor(cancellation);

        Guid sessionId;
        int questionId;

        await using (var db = database.CreateContext(interceptor))
        {
            var sut = BuildService(db, scheduler);
            var start = await sut.StartSessionAsync(
                "1",
                new StartPracticeSessionRequest(
                    UserId: null,
                    SkillNodeId: "fractions_basics",
                    TopicId: 1,
                    SubtopicId: 1,
                    TargetQuestions: 2,
                    PreferredDifficulty: "medium"),
                CancellationToken.None);

            Assert.NotNull(start.Question);

            sessionId = start.SessionId;
            questionId = start.Question!.Id;

            var correctOption = await GetCorrectOptionIdAsync(db, questionId);
            await Assert.ThrowsAnyAsync<OperationCanceledException>(() =>
                sut.SubmitAnswerAsync(
                    "1",
                    sessionId,
                    new SubmitPracticeAnswerRequest(questionId, correctOption.ToString(), 9000),
                    cancellation.Token));
        }

        await using var verification = database.CreateContext();
        Assert.Equal(0, await verification.QuizAttempts.CountAsync());

        var storedItem = await verification.PracticeSessionItems.SingleAsync(x =>
            x.SessionId == sessionId && x.QuestionId == questionId);
        Assert.Null(storedItem.AnsweredAt);
        Assert.Null(storedItem.SubmissionFingerprintJson);
        Assert.Null(storedItem.SettledResponseJson);
    }

    private static PracticeSessionService BuildService(
        ApiDbContext db,
        IWeaknessAnalysisScheduler scheduler,
        IAnswerPatternAntiCheatService? antiCheat = null)
    {
        var bkt = new BktService(new MemoryCache(new MemoryCacheOptions()));
        var selector = new DeterministicQuestionSelector(db);
        var analyticsUpdater = new PracticeAnalyticsUpdater(
            db,
            scheduler,
            NullLogger<PracticeAnalyticsUpdater>.Instance);
        var adaptiveAnalytics = new AdaptiveAnalyticsService(NullLogger<AdaptiveAnalyticsService>.Instance);
        return new PracticeSessionService(
            db,
            selector,
            bkt,
            analyticsUpdater,
            adaptiveAnalytics,
            antiCheat ?? new NoOpAnswerPatternAntiCheatService(),
            NullLogger<PracticeSessionService>.Instance);
    }

    // The real anti-cheat service, as registered in production (the NoOp above hid the P0 bug).
    private static AnswerPatternAntiCheatService CreateRealAntiCheat(ApiDbContext db)
    {
        return new AnswerPatternAntiCheatService(
            db,
            Options.Create(new AntiCheatOptions()),
            new AntiCheatMlPromptBuilder(),
            NullLogger<AnswerPatternAntiCheatService>.Instance);
    }

    private static PracticeBackgroundJobs CreatePracticeBackgroundJobs(
        ApiDbContext db,
        IBackgroundJobClient backgroundJobs,
        IWeaknessAnalysisScheduler scheduler)
    {
        var analyticsUpdater = new PracticeAnalyticsUpdater(
            db,
            scheduler,
            NullLogger<PracticeAnalyticsUpdater>.Instance);
        return new PracticeBackgroundJobs(
            backgroundJobs,
            analyticsUpdater,
            new AdaptiveAnalyticsService(NullLogger<AdaptiveAnalyticsService>.Instance),
            NullLogger<PracticeBackgroundJobs>.Instance);
    }

    private sealed class DeterministicQuestionSelector : IQuestionSelector
    {
        private readonly ApiDbContext _db;

        public DeterministicQuestionSelector(ApiDbContext db)
        {
            _db = db;
        }

        public async Task<SelectedQuestion?> GetNextQuestionAsync(
            QuestionSelectionCriteria criteria,
            CancellationToken ct = default)
        {
            var excluded = criteria.ExcludedQuestionIds?.Distinct().ToHashSet() ?? [];
            var normalizedDifficulty = PracticeDifficulties.Normalize(criteria.Difficulty);
            var targetDifficulty = normalizedDifficulty switch
            {
                PracticeDifficulties.Easy => 2,
                PracticeDifficulties.Medium => 3,
                PracticeDifficulties.Hard => 4,
                _ => 3
            };

            var candidates = await (
                from question in _db.Questions.AsNoTracking().Include(x => x.Options)
                join subtopic in _db.Subtopics.AsNoTracking()
                    on question.SubtopicId equals subtopic.Id
                where (!criteria.SubtopicId.HasValue || question.SubtopicId == criteria.SubtopicId.Value)
                    && (!criteria.TopicId.HasValue || subtopic.TopicId == criteria.TopicId.Value)
                    && !excluded.Contains(question.Id)
                select new
                {
                    Question = question,
                    TopicId = subtopic.TopicId,
                    Distance = Math.Abs(question.Difficulty - targetDifficulty)
                })
                .ToListAsync(ct);

            var candidate = candidates
                .OrderBy(x => x.Distance)
                .ThenBy(x => x.Question.Id)
                .FirstOrDefault();

            if (candidate is null)
                return null;

            return new SelectedQuestion(
                candidate.Question.Id,
                candidate.Question.Text,
                candidate.Question.Options
                    .OrderBy(x => x.Id)
                    .Select(x => new SelectedQuestionOption(
                        x.Id,
                        x.Text,
                        x.IsCorrect,
                        x.TextFormat,
                        x.RenderMode,
                        TranslationHelper.ResolveSemanticsAltText(x.SemanticsAltText, x.Text, x.TextFormat)))
                    .ToList(),
                candidate.TopicId,
                candidate.Question.SubtopicId,
                candidate.Question.Difficulty switch
                {
                    <= 2 => PracticeDifficulties.Easy,
                    3 => PracticeDifficulties.Medium,
                    _ => PracticeDifficulties.Hard
                },
                candidate.Question.CorrectAnswer,
                candidate.Question.TextFormat,
                candidate.Question.TextRenderMode,
                TranslationHelper.ResolveSemanticsAltText(
                    candidate.Question.SemanticsAltText,
                    candidate.Question.Text,
                    candidate.Question.TextFormat));
        }
    }

    private static async Task<int> GetCorrectOptionIdAsync(ApiDbContext db, int questionId)
    {
        var question = await db.Questions
            .Include(x => x.Options)
            .FirstAsync(x => x.Id == questionId);
        return question.Options.First(x => x.IsCorrect).Id;
    }

    private static async Task<int> GetWrongOptionIdAsync(ApiDbContext db, int questionId)
    {
        var question = await db.Questions
            .Include(x => x.Options)
            .FirstAsync(x => x.Id == questionId);
        return question.Options.First(x => !x.IsCorrect).Id;
    }

    private sealed class FakeWeaknessScheduler : IWeaknessAnalysisScheduler
    {
        public Guid? LastEnqueued { get; private set; }

        public bool Enqueue(Guid userId)
        {
            LastEnqueued = userId;
            return true;
        }
    }

    private sealed class RecordingBackgroundJobClient : IBackgroundJobClient
    {
        private int _enqueueCount;
        private readonly int? _failOnCall;

        public RecordingBackgroundJobClient(int? failOnCall = null)
        {
            _failOnCall = failOnCall;
        }

        public int EnqueueCount => _enqueueCount;
        public List<Job> Jobs { get; } = [];

        public string Create(Job job, IState state)
        {
            var call = Interlocked.Increment(ref _enqueueCount);
            if (call == _failOnCall)
                throw new InvalidOperationException("Synthetic Hangfire enqueue failure.");

            Jobs.Add(job);
            return $"job-{call}";
        }

        public bool ChangeState(string jobId, IState state, string expectedState)
        {
            return true;
        }
    }

    private sealed class CancelAfterSaveInterceptor : SaveChangesInterceptor
    {
        private readonly CancellationTokenSource _cancellation;
        private int _saveCount;

        public CancelAfterSaveInterceptor(CancellationTokenSource cancellation)
        {
            _cancellation = cancellation;
        }

        public override ValueTask<int> SavedChangesAsync(
            SaveChangesCompletedEventData eventData,
            int result,
            CancellationToken cancellationToken = default)
        {
            if (Interlocked.Increment(ref _saveCount) == 1)
                _cancellation.Cancel();

            return base.SavedChangesAsync(eventData, result, cancellationToken);
        }
    }

    private sealed class SqliteFileTestDatabase : IAsyncDisposable
    {
        private readonly string _filePath;
        private readonly string _connectionString;

        private SqliteFileTestDatabase(string filePath, string connectionString)
        {
            _filePath = filePath;
            _connectionString = connectionString;
        }

        public static async Task<SqliteFileTestDatabase> CreateAsync()
        {
            var filePath = Path.Combine(Path.GetTempPath(), $"mathlearning-practice-{Guid.NewGuid():N}.db");
            var connectionString = new SqliteConnectionStringBuilder
            {
                DataSource = filePath,
                Mode = SqliteOpenMode.ReadWriteCreate,
                Cache = SqliteCacheMode.Shared,
                Pooling = false,
                DefaultTimeout = 30
            }.ToString();

            var database = new SqliteFileTestDatabase(filePath, connectionString);
            await using var setup = database.CreateContext();
            await setup.Database.EnsureCreatedAsync();
            await setup.Database.ExecuteSqlRawAsync("PRAGMA journal_mode=WAL;");
            await setup.Database.ExecuteSqlRawAsync("PRAGMA busy_timeout=30000;");
            await TestDbContextFactory.SeedAsync(setup);
            return database;
        }

        public ApiDbContext CreateContext(params IInterceptor[] interceptors)
        {
            var builder = new DbContextOptionsBuilder<ApiDbContext>()
                .UseSqlite(_connectionString);

            if (interceptors.Length > 0)
                builder.AddInterceptors(interceptors);

            return new ApiDbContext(builder.Options);
        }

        public async ValueTask DisposeAsync()
        {
            try
            {
                if (File.Exists(_filePath))
                    File.Delete(_filePath);
            }
            catch
            {
            }

            await Task.CompletedTask;
        }
    }
}
