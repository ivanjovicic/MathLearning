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

namespace MathLearning.Tests.Endpoints;

// The answer that completes a classic quiz session earns 10 coins, once per user per UTC day.
// The grant lives in the shared answer path, so live, offline and batch answers all count.
public sealed class DailyQuizRewardPostgresTests
{
    private const int RewardCoins = 10;

    // The profile default is 100 coins (ApiDbContext HasDefaultValue), and EF omits a zero on insert, so the
    // test uses a non-default starting balance and asserts deltas from it.
    private const int StartingCoins = 30;

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task NinthAnswer_GrantsNothing_TenthAnswer_GrantsTen()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var questionIds = Enumerable.Range(1, 10).ToArray();
        var sessionId = await CreateSessionAsync(factory, userId, questionIds);

        for (var index = 0; index < 9; index++)
        {
            var body = await AnswerCorrectlyAsync(factory, client, userId, sessionId, questionIds[index]);
            Assert.False(body.TryGetProperty("sessionReward", out _), $"answer {index + 1} must not carry a session reward");
        }
        Assert.Equal(StartingCoins, (await ReadCoinsAsync(factory, userId)).Coins);

        var last = await AnswerCorrectlyAsync(factory, client, userId, sessionId, questionIds[9]);
        var reward = last.GetProperty("sessionReward");
        Assert.Equal(RewardCoins, reward.GetProperty("coins").GetInt32());
        Assert.Equal(StartingCoins + RewardCoins, reward.GetProperty("coinsBalance").GetInt32());

        var coins = await ReadCoinsAsync(factory, userId);
        Assert.Equal(StartingCoins + RewardCoins, coins.Coins);
        Assert.Equal(RewardCoins, coins.TotalCoinsEarned);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task AllWrongAnswers_StillGrantTen()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var questionIds = Enumerable.Range(1, 10).ToArray();
        var sessionId = await CreateSessionAsync(factory, userId, questionIds);

        JsonElement last = default;
        foreach (var questionId in questionIds)
        {
            last = await AnswerAsync(factory, client, userId, sessionId, questionId, "wrong-answer-text");
        }

        Assert.Equal(RewardCoins, last.GetProperty("sessionReward").GetProperty("coins").GetInt32());
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task SecondClassicSessionSameDay_GrantsNothing()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var firstSession = await CreateSessionAsync(factory, userId, [1]);
        var secondSession = await CreateSessionAsync(factory, userId, [2]);

        var first = await AnswerCorrectlyAsync(factory, client, userId, firstSession, 1);
        Assert.Equal(RewardCoins, first.GetProperty("sessionReward").GetProperty("coins").GetInt32());

        var second = await AnswerCorrectlyAsync(factory, client, userId, secondSession, 2);
        Assert.False(second.TryGetProperty("sessionReward", out _));

        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task KeyedReplayOfCompletingAnswer_ReturnsSameReward_AndGrantsNothing()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var sessionId = await CreateSessionAsync(factory, userId, [1]);
        var correctOptionId = await ReadCorrectOptionIdAsync(factory, 1);
        var key = $"daily-quiz-reward-replay-{Guid.NewGuid():N}";
        var payload = new
        {
            sessionId = sessionId.ToString(),
            questionId = 1,
            answer = correctOptionId.ToString(),
            timeSpentSeconds = 5,
            operationId = key,
            idempotencyKey = key
        };

        var first = await SendLiveAnswerAsync(client, userId, payload);
        var replay = await SendLiveAnswerAsync(client, userId, payload);

        Assert.Equal(HttpStatusCode.OK, first.Status);
        Assert.Equal(HttpStatusCode.OK, replay.Status);
        var firstReward = JsonDocument.Parse(first.Body).RootElement.GetProperty("sessionReward").GetRawText();
        var replayReward = JsonDocument.Parse(replay.Body).RootElement.GetProperty("sessionReward").GetRawText();
        Assert.Equal(firstReward, replayReward);
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task OfflineReplayOfCompletingAnswer_GrantsNothing_Twice()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var sessionId = await CreateSessionAsync(factory, userId, [1]);
        var correctOptionId = await ReadCorrectOptionIdAsync(factory, 1);
        var payload = BuildOfflinePayload(sessionId, 1, correctOptionId.ToString(), DateTime.UtcNow.AddMinutes(-5));

        var first = await SendOfflineAsync(client, userId, payload);
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);

        var replay = await SendOfflineAsync(client, userId, payload);
        Assert.Equal(HttpStatusCode.OK, replay.StatusCode);
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task TwoParallelLastAnswers_GrantOnce()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var questionIds = Enumerable.Range(1, 10).ToArray();
        var sessionId = await CreateSessionAsync(factory, userId, questionIds);
        foreach (var questionId in questionIds.Take(8))
        {
            await AnswerCorrectlyAsync(factory, client, userId, sessionId, questionId);
        }

        var ninth = AnswerCorrectlyAsync(factory, client, userId, sessionId, questionIds[8]);
        var tenth = AnswerCorrectlyAsync(factory, client, userId, sessionId, questionIds[9]);
        var bodies = await Task.WhenAll(ninth, tenth).WaitAsync(TimeSpan.FromSeconds(60));

        var rewarded = bodies.Count(body => body.TryGetProperty("sessionReward", out _));
        Assert.Equal(1, rewarded);
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task TwoParallelIdenticalLastAnswers_GrantOnce()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var sessionId = await CreateSessionAsync(factory, userId, [1]);
        var correctOptionId = await ReadCorrectOptionIdAsync(factory, 1);
        // Offline submits carry no ledger row, so this checks the reward rule itself. Identical keyed live
        // requests racing on the idempotency ledger return INTERNAL_ERROR on the current code; that is a
        // separate, pre-existing defect and is not covered here.
        var payload = BuildOfflinePayload(sessionId, 1, correctOptionId.ToString(), DateTime.UtcNow.AddMinutes(-5));

        var responses = await Task.WhenAll(
                SendOfflineAsync(client, userId, payload),
                SendOfflineAsync(client, userId, payload))
            .WaitAsync(TimeSpan.FromSeconds(60));

        foreach (var response in responses)
        {
            Assert.True(response.StatusCode == HttpStatusCode.OK, $"{response.StatusCode}");
        }
        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task OfflineLastAnswer_CountsTowardCompletion_AndGrants()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        var questionIds = Enumerable.Range(1, 10).ToArray();
        var sessionId = await CreateSessionAsync(factory, userId, questionIds);
        foreach (var questionId in questionIds.Take(9))
        {
            await AnswerCorrectlyAsync(factory, client, userId, sessionId, questionId);
        }

        var correctOptionId = await ReadCorrectOptionIdAsync(factory, 10);
        var payload = BuildOfflinePayload(sessionId, 10, correctOptionId.ToString(), DateTime.UtcNow.AddMinutes(-5));
        var response = await SendOfflineAsync(client, userId, payload);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        Assert.Equal(StartingCoins + RewardCoins, (await ReadCoinsAsync(factory, userId)).Coins);
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task NextUtcDay_GrantsAgain()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);
        await InsertYesterdayRewardRowAsync(factory, userId);

        var sessionId = await CreateSessionAsync(factory, userId, [1]);
        var body = await AnswerCorrectlyAsync(factory, client, userId, sessionId, 1);

        Assert.Equal(RewardCoins, body.GetProperty("sessionReward").GetProperty("coins").GetInt32());
        Assert.Equal(1, await CountTodayRewardRowsAsync(factory, userId));
    }

    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task CoinsEndpoint_ReportsDailyQuizReward_AndEarnedToday()
    {
        var userId = NewUserId();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        using var client = factory.CreateClient();
        await EnsureUserAsync(factory, userId);

        var before = await ReadCoinsEndpointAsync(client, userId);
        Assert.Equal(RewardCoins, before.GetProperty("dailyQuizReward").GetProperty("coins").GetInt32());
        Assert.False(before.GetProperty("dailyQuizReward").GetProperty("earnedToday").GetBoolean());

        var sessionId = await CreateSessionAsync(factory, userId, [1]);
        await AnswerCorrectlyAsync(factory, client, userId, sessionId, 1);

        var after = await ReadCoinsEndpointAsync(client, userId);
        Assert.True(after.GetProperty("dailyQuizReward").GetProperty("earnedToday").GetBoolean());
    }

    private static string NewUserId() => $"daily-quiz-reward-{Guid.NewGuid():N}";

    private static async Task<JsonElement> AnswerCorrectlyAsync(
        PostgresWebApplicationFactory<Program> factory,
        HttpClient client,
        string userId,
        Guid sessionId,
        int questionId)
    {
        var correctOptionId = await ReadCorrectOptionIdAsync(factory, questionId);
        return await AnswerAsync(factory, client, userId, sessionId, questionId, correctOptionId.ToString());
    }

    private static async Task<JsonElement> AnswerAsync(
        PostgresWebApplicationFactory<Program> factory,
        HttpClient client,
        string userId,
        Guid sessionId,
        int questionId,
        string answer)
    {
        var result = await SendLiveAnswerAsync(client, userId, new
        {
            sessionId = sessionId.ToString(),
            questionId,
            answer,
            timeSpentSeconds = 5
        });
        Assert.Equal(HttpStatusCode.OK, result.Status);
        return JsonDocument.Parse(result.Body).RootElement.Clone();
    }

    private static async Task<(HttpStatusCode Status, string Body)> SendLiveAnswerAsync(
        HttpClient client,
        string userId,
        object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/answer")
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        using var response = await client.SendAsync(request);
        return (response.StatusCode, await response.Content.ReadAsStringAsync());
    }

    private static object BuildOfflinePayload(Guid sessionId, int questionId, string answer, DateTime answeredAt)
        => new
        {
            sessionId = sessionId.ToString(),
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

    private static async Task<HttpResponseMessage> SendOfflineAsync(HttpClient client, string userId, object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/offline-submit")
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await client.SendAsync(request);
    }

    private static async Task<JsonElement> ReadCoinsEndpointAsync(HttpClient client, string userId)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/user/coins");
        request.Headers.Add("X-Test-UserId", userId);
        using var response = await client.SendAsync(request);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return JsonDocument.Parse(await response.Content.ReadAsStringAsync()).RootElement.Clone();
    }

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
            Coins = StartingCoins,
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

    private static async Task<Guid> CreateSessionAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int[] questionIds)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var questions = await db.Questions
            .Include(item => item.Options)
            .Include(item => item.Steps)
            .Where(item => questionIds.Contains(item.Id))
            .ToListAsync();
        Assert.Equal(questionIds.Length, questions.Count);
        foreach (var question in questions.Where(question => question.CurrentVersionNumber <= 0))
            question.SetCurrentVersionNumber(1);

        var session = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow
        };
        session.SetIssuedQuestions(questions);
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id;
    }

    private static async Task<int> ReadCorrectOptionIdAsync(PostgresWebApplicationFactory<Program> factory, int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(item => item.Options)
            .SingleAsync(item => item.Id == questionId);
        return question.Options.Single(option => option.IsCorrect).Id;
    }

    private static async Task<(int Coins, int TotalCoinsEarned)> ReadCoinsAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var profile = await db.UserProfiles.AsNoTracking().SingleAsync(item => item.UserId == userId);
        return (profile.Coins, profile.TotalCoinsEarned);
    }

    private static async Task<int> CountTodayRewardRowsAsync(PostgresWebApplicationFactory<Program> factory, string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.EconomyTransactions.AsNoTracking()
            .CountAsync(item => item.UserId == userId
                && item.TransactionType == "quiz_reward"
                && item.IdempotencyKey == $"quiz_reward:{DailyRewardDates.Today}");
    }

    private static async Task InsertYesterdayRewardRowAsync(PostgresWebApplicationFactory<Program> factory, string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var now = DateTime.UtcNow.AddDays(-1);
        db.EconomyTransactions.Add(new EconomyTransaction
        {
            UserId = userId,
            TransactionType = "quiz_reward",
            IdempotencyKey = $"quiz_reward:{DailyRewardDates.KeyOffsetFromToday(-1)}",
            Status = EconomyTransactionStatus.Completed,
            RequestHash = "test-yesterday",
            RequestJson = "{}",
            ResultJson = "{\"coins\":10,\"coinsBalance\":10}",
            CreatedAtUtc = now,
            CompletedAtUtc = now,
            UpdatedAtUtc = now,
            AttemptCount = 1
        });
        await db.SaveChangesAsync();
    }
}
