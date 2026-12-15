using System.Data.Common;
using System.Net;
using System.Text;
using System.Text.Json;
using MathLearning.Api;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.DependencyInjection;
using Xunit.Abstractions;

namespace MathLearning.Tests.Endpoints;

public sealed class OfflineBatchSubmitConcurrentPostgresTests(ITestOutputHelper output)
{
    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task OfflineSubmit_ConcurrentIdenticalRequests_SettleExactlyOnce()
    {
        var userId = NewUserId();
        var barrier = new UserAnswerReadBarrier(userId);
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new ConcurrentPostgresWebApplicationFactory(database, barrier);
        using var client = factory.CreateClient();

        using (var providerScope = factory.Services.CreateScope())
        {
            var db = providerScope.ServiceProvider.GetRequiredService<ApiDbContext>();
            Assert.Equal("Npgsql.EntityFrameworkCore.PostgreSQL", db.Database.ProviderName);
            Assert.True(await db.Database.CanConnectAsync());
            output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: api_provider=Npgsql.EntityFrameworkCore.PostgreSQL; endpoint=/api/quiz/offline-submit; case=concurrent-identical-request");
        }

        await EnsureUserAsync(factory, userId);
        var sessionId = await CreateIssuedSessionAsync(factory, userId, questionId: 1);
        var issuedCorrectOptionId = await ReadIssuedCorrectOptionIdAsync(factory, sessionId, questionId: 1);
        var beforeSession = await ReadSessionSnapshotAsync(factory, sessionId);
        var answeredAt = DateTime.UtcNow.AddMinutes(-5);
        var payload = BuildPayload(sessionId, issuedCorrectOptionId, answeredAt);

        var firstRequest = PostAsUserAsync(client, userId, payload);
        var secondRequest = PostAsUserAsync(client, userId, payload);
        var responses = await Task.WhenAll(firstRequest, secondRequest)
            .WaitAsync(TimeSpan.FromSeconds(60));

        Assert.True(barrier.MatchingReadCount >= 2, "Both serializable requests must reach the existing-answer read before either continues.");
        Assert.All(responses, response => Assert.Equal(HttpStatusCode.OK, response.StatusCode));
        var responseBodies = await Task.WhenAll(responses.Select(ReadJsonAsync));
        var importedCounts = responseBodies.Select(body => body.GetProperty("importedCount").GetInt32()).ToArray();
        Assert.Equal(1, importedCounts.Sum());
        Assert.Contains(0, importedCounts);
        Assert.Contains(1, importedCounts);
        Assert.All(responseBodies, body => Assert.Equal(10, body.GetProperty("newXp").GetInt32()));
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: two identical requests overlapped at the no-existing-answer read and returned one import plus one replay");

        await AssertSettledOnceAsync(factory, userId, issuedCorrectOptionId);
        Assert.Equal(beforeSession, await ReadSessionSnapshotAsync(factory, sessionId));
        output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: concurrent settlement created one answer, audit, progress/XP update and outbox effect; issued session stayed unchanged");
    }

    private static string NewUserId() => $"offline-concurrent-postgres-{Guid.NewGuid():N}";

    private static object BuildPayload(string sessionId, int correctOptionId, DateTime answeredAt)
        => new
        {
            sessionId,
            answers = new[]
            {
                new
                {
                    questionId = 1,
                    answer = correctOptionId.ToString(),
                    timeSpent = 5,
                    isCorrectOffline = true,
                    answeredAt = answeredAt.ToString("O")
                }
            }
        };

    private static async Task EnsureUserAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId)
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

    private static async Task<int> ReadIssuedCorrectOptionIdAsync(
        PostgresWebApplicationFactory<Program> factory,
        string sessionId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var session = await db.QuizSessions.SingleAsync(item => item.Id == Guid.Parse(sessionId));
        Assert.True(session.HasIssuedQuestion(questionId));
        var snapshot = Assert.IsType<IssuedQuestionContentSnapshot>(session.GetIssuedQuestionSnapshot(questionId));
        Assert.True(snapshot.VersionNumber > 0);
        var correctOptionId = Assert.Single(snapshot.Options, option => option.IsCorrect).Id;
        Assert.True(correctOptionId > 0);
        return correctOptionId;
    }

    private static async Task<SessionSnapshot> ReadSessionSnapshotAsync(
        PostgresWebApplicationFactory<Program> factory,
        string sessionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.QuizSessions.AsNoTracking()
            .Where(session => session.Id == Guid.Parse(sessionId))
            .Select(session => new SessionSnapshot(
                session.Id,
                session.UserId,
                session.IssuedQuestionIdsJson,
                session.StartedAt))
            .SingleAsync();
    }

    private static async Task<HttpResponseMessage> PostAsUserAsync(
        HttpClient client,
        string userId,
        object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/offline-submit")
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await client.SendAsync(request);
    }

    private static async Task<JsonElement> ReadJsonAsync(HttpResponseMessage response)
    {
        using (response)
        using (var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync()))
            return json.RootElement.Clone();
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

        var audit = await db.UserAnswerAudits.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.Equal(10, audit.AwardedXp);
        Assert.True(audit.IsFirstTimeCorrect);

        var stat = await db.UserQuestionStats.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.Equal(1, stat.Attempts);
        Assert.Equal(1, stat.CorrectAttempts);

        var profile = await db.UserProfiles.SingleAsync(item => item.UserId == userId);
        Assert.Equal(10, profile.Xp);
        Assert.Equal(10, profile.DailyXp);
        Assert.Equal(10, profile.WeeklyXp);
        Assert.Equal(10, profile.MonthlyXp);
        Assert.Equal(1, profile.Level);

        var outboxPayloads = await db.Outbox.AsNoTracking()
            .Select(message => message.PayloadJson)
            .ToListAsync();
        Assert.Single(outboxPayloads, payload => payload.Contains(userId, StringComparison.Ordinal));
    }

    private sealed class ConcurrentPostgresWebApplicationFactory(
        PostgresTestDatabase database,
        UserAnswerReadBarrier barrier)
        : PostgresWebApplicationFactory<Program>(database)
    {
        protected override void ConfigureApiDb(DbContextOptionsBuilder options)
            => options.AddInterceptors(new UserAnswerReadBarrierInterceptor(barrier));
    }

    private sealed class UserAnswerReadBarrier(string userId)
    {
        private readonly TaskCompletionSource<bool> bothRequestsArrived =
            new(TaskCreationOptions.RunContinuationsAsynchronously);
        private int matchingReadCount;

        public int MatchingReadCount => Volatile.Read(ref matchingReadCount);

        public async Task ArriveAndWaitAsync(CancellationToken cancellationToken)
        {
            if (Interlocked.Increment(ref matchingReadCount) == 2)
                bothRequestsArrived.TrySetResult(true);

            await bothRequestsArrived.Task.WaitAsync(TimeSpan.FromSeconds(30), cancellationToken);
        }

        public bool Matches(DbCommand command)
            => command.CommandText.Contains("\"UserAnswers\"", StringComparison.Ordinal) &&
               command.Parameters.Cast<DbParameter>().Any(parameter =>
                   parameter.Value is string value && string.Equals(value, userId, StringComparison.Ordinal));
    }

    private sealed class UserAnswerReadBarrierInterceptor(UserAnswerReadBarrier barrier) : DbCommandInterceptor
    {
        public override async ValueTask<InterceptionResult<DbDataReader>> ReaderExecutingAsync(
            DbCommand command,
            CommandEventData eventData,
            InterceptionResult<DbDataReader> result,
            CancellationToken cancellationToken = default)
        {
            if (barrier.Matches(command))
                await barrier.ArriveAndWaitAsync(cancellationToken);

            return result;
        }
    }

    private sealed record SessionSnapshot(Guid Id, string UserId, string IssuedQuestionIdsJson, DateTime StartedAt);
}
