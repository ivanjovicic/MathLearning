using System.Net;
using System.Text;
using System.Text.Json;
using MathLearning.Api;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Xunit.Abstractions;

namespace MathLearning.Tests.Endpoints;

public sealed class OfflineBatchSubmitPostgresTests(ITestOutputHelper output)
{
    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task OfflineSubmit_Postgres_EnforcesIssuedSnapshotRollbackRetryReplayAndIdentityIsolation()
    {
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new FailureInjectingPostgresWebApplicationFactory(database);
        using var client = factory.CreateClient();

        using (var providerScope = factory.Services.CreateScope())
        {
            var db = providerScope.ServiceProvider.GetRequiredService<ApiDbContext>();
            Assert.Equal("Npgsql.EntityFrameworkCore.PostgreSQL", db.Database.ProviderName);
            Assert.True(await db.Database.CanConnectAsync());
            output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: api_provider=Npgsql.EntityFrameworkCore.PostgreSQL; endpoint=/api/quiz/offline-submit");
        }

        var settledUser = NewUserId("issued-snapshot");
        await EnsureUserAsync(factory, settledUser);
        var issuedSessionId = await CreateIssuedSessionAsync(factory, settledUser, questionId: 1);
        var issuedSnapshot = await ReadIssuedSnapshotAsync(factory, issuedSessionId, questionId: 1);
        Assert.True(issuedSnapshot.VersionNumber > 0);
        Assert.Equal(1, issuedSnapshot.Options.Count(option => option.IsCorrect));
        var issuedCorrectOptionId = issuedSnapshot.Options.Single(option => option.IsCorrect).Id;
        Assert.True(issuedCorrectOptionId > 0);

        var replacementCorrectOptionId = await ChangeLiveCorrectOptionAsync(
            factory,
            questionId: 1,
            issuedCorrectOptionId);
        Assert.NotEqual(issuedCorrectOptionId, replacementCorrectOptionId);

        var answeredAt = DateTime.UtcNow.AddMinutes(-5);
        var payload = BuildPayload(issuedSessionId, 1, issuedCorrectOptionId.ToString(), answeredAt);

        factory.FailureInterceptor.Arm();
        var failed = await PostAsUserAsync(client, settledUser, "/api/quiz/offline-submit", payload);
        Assert.Equal(HttpStatusCode.InternalServerError, failed.StatusCode);
        Assert.Equal(1, factory.FailureInterceptor.ThrowCount);
        await AssertNoSettlementAsync(factory, [settledUser]);
        await AssertNoQuizAttemptOutboxAsync(factory, settledUser);
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: injected-after-answer-save rolled back ApiDbContext transaction");

        factory.FailureInterceptor.Disarm();
        var retry = await PostAsUserAsync(client, settledUser, "/api/quiz/offline-submit", payload);
        Assert.Equal(HttpStatusCode.OK, retry.StatusCode);
        var retryJson = await ReadJsonAsync(retry);
        Assert.Equal(1, retryJson.GetProperty("importedCount").GetInt32());
        Assert.Equal(10, retryJson.GetProperty("newXp").GetInt32());
        await AssertSettledOnceAsync(factory, settledUser, issuedCorrectOptionId);
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: stale live question did not replace issued version during grading");

        var replay = await PostAsUserAsync(client, settledUser, "/api/quiz/offline-submit", payload);
        Assert.Equal(HttpStatusCode.OK, replay.StatusCode);
        var replayJson = await ReadJsonAsync(replay);
        Assert.Equal(0, replayJson.GetProperty("importedCount").GetInt32());
        Assert.Equal(10, replayJson.GetProperty("newXp").GetInt32());

        // Offline answer identity is user + question + normalized answeredAt; this legacy route
        // does not accept a separate operationId conflict contract. Reusing that identity with a
        // changed body must leave the first durable result untouched and must not settle again.
        var changedReplay = await PostAsUserAsync(
            client,
            settledUser,
            "/api/quiz/offline-submit",
            BuildPayload(issuedSessionId, 1, replacementCorrectOptionId.ToString(), answeredAt));
        Assert.Equal(HttpStatusCode.OK, changedReplay.StatusCode);
        Assert.Equal(0, (await ReadJsonAsync(changedReplay)).GetProperty("importedCount").GetInt32());
        await AssertSettledOnceAsync(factory, settledUser, issuedCorrectOptionId);
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: replay and changed body at same answer identity produced no duplicate side effects");

        var missingUser = NewUserId("missing-session");
        var foreignOwner = NewUserId("foreign-owner");
        var foreignCaller = NewUserId("foreign-caller");
        var legacyUser = NewUserId("legacy-id-only");
        var unissuedUser = NewUserId("unissued-question");
        foreach (var userId in new[] { missingUser, foreignOwner, foreignCaller, legacyUser, unissuedUser })
            await EnsureUserAsync(factory, userId);

        var foreignSessionId = await CreateIssuedSessionAsync(factory, foreignOwner, questionId: 1);
        var legacySessionId = await CreateIdOnlySessionAsync(factory, legacyUser, questionId: 1);
        var unissuedSessionId = await CreateIssuedSessionAsync(factory, unissuedUser, questionId: 1);
        var invalidUsers = new[] { missingUser, foreignOwner, foreignCaller, legacyUser, unissuedUser };
        var beforeRejectedRequests = await ReadSessionSnapshotsAsync(factory, invalidUsers);
        Assert.Equal(3, beforeRejectedRequests.Length);
        Assert.Contains(beforeRejectedRequests, session => session.Id == Guid.Parse(foreignSessionId));
        Assert.Contains(beforeRejectedRequests, session => session.Id == Guid.Parse(legacySessionId));
        Assert.Contains(beforeRejectedRequests, session => session.Id == Guid.Parse(unissuedSessionId));

        var missingResponse = await PostAsUserAsync(
            client,
            missingUser,
            "/api/quiz/offline-submit",
            BuildPayload(Guid.NewGuid().ToString(), 1, issuedCorrectOptionId.ToString(), answeredAt));
        await AssertSessionRejectedAsync(missingResponse);

        var foreignResponse = await PostAsUserAsync(
            client,
            foreignCaller,
            "/api/quiz/offline-submit",
            BuildPayload(foreignSessionId, 1, issuedCorrectOptionId.ToString(), answeredAt));
        await AssertSessionRejectedAsync(foreignResponse);

        var legacyResponse = await PostAsUserAsync(
            client,
            legacyUser,
            "/api/quiz/offline-submit",
            BuildPayload(legacySessionId, 1, issuedCorrectOptionId.ToString(), answeredAt));
        await AssertSessionRejectedAsync(legacyResponse);

        var unissuedResponse = await PostAsUserAsync(
            client,
            unissuedUser,
            "/api/quiz/offline-submit",
            BuildPayload(unissuedSessionId, questionId: 2, answer: "1", answeredAt));
        await AssertSessionRejectedAsync(unissuedResponse);

        Assert.Equal(beforeRejectedRequests, await ReadSessionSnapshotsAsync(factory, invalidUsers));
        await AssertNoSettlementAsync(factory, invalidUsers);
        foreach (var userId in invalidUsers)
            await AssertNoQuizAttemptOutboxAsync(factory, userId);
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: missing, foreign, legacy id-only and unissued session identities rejected without creating or changing sessions or settlement");
    }

    private static string NewUserId(string prefix) => $"offline-postgres-{prefix}-{Guid.NewGuid():N}";

    private static object BuildPayload(string sessionId, int questionId, string answer, DateTime answeredAt)
        => new
        {
            sessionId,
            answers = new[]
            {
                new
                {
                    questionId,
                    answer,
                    timeSpent = 5,
                    isCorrectOffline = true,
                    answeredAt = answeredAt.ToString("O")
                }
            }
        };

    private static async Task EnsureUserAsync(PostgresWebApplicationFactory<Program> factory, string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        var createResult = await userManager.CreateAsync(new IdentityUser
        {
            Id = userId,
            UserName = userId,
            Email = $"{userId}@example.test"
        });
        Assert.True(createResult.Succeeded, string.Join(", ", createResult.Errors.Select(error => error.Description)));

        db.UserProfiles.Add(new UserProfile
        {
            UserId = userId,
            Username = userId,
            DisplayName = userId,
            Coins = 0,
            Xp = 0,
            DailyXp = 0,
            WeeklyXp = 0,
            MonthlyXp = 0,
            Level = 1,
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        });
        await db.SaveChangesAsync();
    }

    private static async Task<string> CreateIssuedSessionAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(item => item.Options)
            .Include(item => item.Steps)
            .SingleAsync(item => item.Id == questionId);
        if (question.CurrentVersionNumber <= 0)
            question.SetCurrentVersionNumber(1);

        var session = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow
        };
        session.SetIssuedQuestions([question]);
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id.ToString();
    }

    private static async Task<string> CreateIdOnlySessionAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var session = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow.AddMinutes(-5)
        };
        session.SetIssuedQuestionIds([questionId]);
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id.ToString();
    }

    private static async Task<IssuedQuestionContentSnapshot> ReadIssuedSnapshotAsync(
        PostgresWebApplicationFactory<Program> factory,
        string sessionId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var session = await db.QuizSessions.SingleAsync(item => item.Id == Guid.Parse(sessionId));
        Assert.True(session.HasIssuedQuestion(questionId));
        return Assert.IsType<IssuedQuestionContentSnapshot>(session.GetIssuedQuestionSnapshot(questionId));
    }

    private static async Task<int> ChangeLiveCorrectOptionAsync(
        PostgresWebApplicationFactory<Program> factory,
        int questionId,
        int issuedCorrectOptionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions.Include(item => item.Options).SingleAsync(item => item.Id == questionId);
        var replacement = question.Options.First(option => option.Id != issuedCorrectOptionId);
        foreach (var option in question.Options)
            option.Update(option.Text, option.Id == replacement.Id, option.Order);
        question.SetCorrectOptionId(replacement.Id);
        question.SetCurrentVersionNumber(question.CurrentVersionNumber + 1);
        await db.SaveChangesAsync();
        return replacement.Id;
    }

    private static async Task<HttpResponseMessage> PostAsUserAsync(
        HttpClient client,
        string userId,
        string path,
        object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, path)
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await client.SendAsync(request);
    }

    private static async Task AssertSessionRejectedAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal("QUIZ_SESSION_NOT_FOUND", json.RootElement.GetProperty("errorCode").GetString());
    }

    private static async Task<JsonElement> ReadJsonAsync(HttpResponseMessage response)
    {
        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return json.RootElement.Clone();
    }

    private static async Task AssertNoSettlementAsync(
        PostgresWebApplicationFactory<Program> factory,
        IReadOnlyCollection<string> userIds)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await db.UserAnswers.AnyAsync(answer => userIds.Contains(answer.UserId)));
        Assert.False(await db.UserAnswerAudits.AnyAsync(audit => userIds.Contains(audit.UserId)));
        Assert.False(await db.UserQuestionStats.AnyAsync(stat => userIds.Contains(stat.UserId)));
        Assert.False(await db.UserXpEvents.AnyAsync(evt => userIds.Contains(evt.UserId)));
        foreach (var userId in userIds)
        {
            var profile = await db.UserProfiles.SingleAsync(item => item.UserId == userId);
            Assert.Equal(0, profile.Xp);
            Assert.Equal(0, profile.DailyXp);
            Assert.Equal(0, profile.WeeklyXp);
            Assert.Equal(0, profile.MonthlyXp);
            Assert.Equal(1, profile.Level);
            Assert.Null(profile.LastActivityDay);
        }
    }

    private static async Task AssertNoQuizAttemptOutboxAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var payloads = await db.Outbox.AsNoTracking().Select(message => message.PayloadJson).ToListAsync();
        Assert.DoesNotContain(payloads, payload => payload.Contains(userId, StringComparison.Ordinal));
    }

    private static async Task<SessionSnapshot[]> ReadSessionSnapshotsAsync(
        PostgresWebApplicationFactory<Program> factory,
        IReadOnlyCollection<string> userIds)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.QuizSessions.AsNoTracking()
            .Where(session => userIds.Contains(session.UserId))
            .OrderBy(session => session.UserId)
            .ThenBy(session => session.Id)
            .Select(session => new SessionSnapshot(
                session.Id,
                session.UserId,
                session.IssuedQuestionIdsJson,
                session.StartedAt))
            .ToArrayAsync();
    }

    private static async Task AssertSettledOnceAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int issuedCorrectOptionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var answer = await db.UserAnswers.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.True(answer.IsCorrect);
        Assert.Equal(issuedCorrectOptionId.ToString(), answer.Answer);
        Assert.Equal(1, await db.UserAnswers.CountAsync(item => item.UserId == userId));
        Assert.Equal(1, await db.UserAnswerAudits.CountAsync(item => item.UserId == userId));
        Assert.Equal(1, await db.UserQuestionStats.CountAsync(item => item.UserId == userId));
        Assert.Equal(1, await db.UserXpEvents.CountAsync(item => item.UserId == userId));

        var stat = await db.UserQuestionStats.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.Equal(1, stat.Attempts);
        Assert.Equal(1, stat.CorrectAttempts);
        var profile = await db.UserProfiles.SingleAsync(item => item.UserId == userId);
        Assert.Equal(10, profile.Xp);
        Assert.Equal(10, profile.DailyXp);
        Assert.Equal(10, profile.WeeklyXp);
        Assert.Equal(10, profile.MonthlyXp);

        var payloads = await db.Outbox.AsNoTracking().Select(message => message.PayloadJson).ToListAsync();
        Assert.Single(payloads, payload => payload.Contains(userId, StringComparison.Ordinal));
    }

    private sealed class FailureInjectingPostgresWebApplicationFactory(PostgresTestDatabase database)
        : PostgresWebApplicationFactory<Program>(database)
    {
        public RelationalOfflineBatchFailureInterceptor FailureInterceptor { get; } = new();

        protected override void ConfigureApiDb(DbContextOptionsBuilder options)
            => options.AddInterceptors(FailureInterceptor);
    }

    private sealed record SessionSnapshot(Guid Id, string UserId, string IssuedQuestionIdsJson, DateTime StartedAt);
}

public sealed class PostgresProviderFactAttribute : FactAttribute
{
    public PostgresProviderFactAttribute()
    {
        if (!string.Equals(
                Environment.GetEnvironmentVariable("POSTGRES_PROVIDER_TESTS_REQUIRED"),
                "1",
                StringComparison.Ordinal))
        {
            Skip = "Set POSTGRES_PROVIDER_TESTS_REQUIRED=1 to execute this isolated PostgreSQL provider test.";
        }
    }
}
