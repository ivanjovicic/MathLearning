using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using MathLearning.Api;
using MathLearning.Application.DTOs.Practice;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Tests.Helpers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace MathLearning.Tests.Endpoints;

// P0 regression: on PostgreSQL the real anti-cheat history loader ran three queries on one
// ApiDbContext concurrently, so practice answers failed and were reported as 409. A later fix
// also needed a unique quiz_attempt key per settled answer. These run the full HTTP stack on
// PostgreSQL with the real anti-cheat service (the factory does not replace it).
public sealed class PracticeSessionAntiCheatPostgresTests
{
    private const string FirstLearnerId = "pg-practice-learner";
    private const string SecondLearnerId = "pg-practice-second-learner";

    [Fact]
    public async Task ThreeAnswersThenComplete_OnPostgresWithRealAntiCheat_Succeeds()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory, FirstLearnerId);

        var (sessionId, questionId) = await StartAsync(client, targetQuestions: 3);
        var answeredQuestionIds = new List<int>();

        for (var step = 0; step < 3; step++)
        {
            var answer = await AnswerCorrectlyAsync(factory, client, sessionId, questionId);
            Assert.Equal(HttpStatusCode.OK, answer.StatusCode);
            Assert.True(answer.Data.GetProperty("isCorrect").GetBoolean());
            answeredQuestionIds.Add(questionId);

            if (step < 2)
                questionId = NextQuestionId(answer);
        }

        Assert.Equal(3, answeredQuestionIds.Distinct().Count());

        var complete = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/complete");
        Assert.Equal(HttpStatusCode.OK, complete.StatusCode);
        Assert.Equal("Completed", complete.Data.GetProperty("status").GetString());
    }

    [Fact]
    public async Task TwoLearners_InterleavedOnSharedPostgresDatabase_SettleIndependently()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var first = CreateClient(factory, FirstLearnerId);
        var second = CreateClient(factory, SecondLearnerId);

        var (firstSession, firstQuestion) = await StartAsync(first, targetQuestions: 2);
        var firstAnswer = await AnswerCorrectlyAsync(factory, first, firstSession, firstQuestion);
        Assert.Equal(HttpStatusCode.OK, firstAnswer.StatusCode);

        var (secondSession, secondQuestion) = await StartAsync(second, targetQuestions: 2);
        var secondAnswer = await AnswerCorrectlyAsync(factory, second, secondSession, secondQuestion);
        Assert.Equal(HttpStatusCode.OK, secondAnswer.StatusCode);

        var firstFollowUp = await AnswerCorrectlyAsync(factory, first, firstSession, NextQuestionId(firstAnswer));
        Assert.Equal(HttpStatusCode.OK, firstFollowUp.StatusCode);

        var secondFollowUp = await AnswerCorrectlyAsync(factory, second, secondSession, NextQuestionId(secondAnswer));
        Assert.Equal(HttpStatusCode.OK, secondFollowUp.StatusCode);

        var secondComplete = await SendAsync(second, HttpMethod.Post, $"/api/practice/session/{secondSession}/complete");
        Assert.Equal(HttpStatusCode.OK, secondComplete.StatusCode);

        var firstComplete = await SendAsync(first, HttpMethod.Post, $"/api/practice/session/{firstSession}/complete");
        Assert.Equal(HttpStatusCode.OK, firstComplete.StatusCode);

        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var keys = await db.QuizAttempts
            .Where(x => x.QuizId == firstSession || x.QuizId == secondSession)
            .Select(x => x.AttemptKey)
            .ToListAsync();

        Assert.Equal(4, keys.Count);
        Assert.All(keys, key => Assert.False(string.IsNullOrWhiteSpace(key)));
        Assert.All(keys, key => Assert.True(key.Length <= 160));
        Assert.Equal(4, keys.Distinct().Count());
    }

    [Fact]
    public async Task ReplayOfSameAnswer_OnPostgres_ReturnsSameResultAndNoExtraXp()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory, FirstLearnerId);

        var (sessionId, questionId) = await StartAsync(client, targetQuestions: 2);
        var answer = new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: true), 12000);

        var first = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer", answer);
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);
        var xpAfterFirst = await SessionXpAsync(factory, sessionId);

        var replay = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer", answer);
        Assert.Equal(HttpStatusCode.OK, replay.StatusCode);
        Assert.Equal(first.Data.GetProperty("isCorrect").GetBoolean(), replay.Data.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(first.Data.GetProperty("xpEarned").GetInt32(), replay.Data.GetProperty("xpEarned").GetInt32());
        Assert.Equal(xpAfterFirst, await SessionXpAsync(factory, sessionId));

        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.Equal(1, await db.QuizAttempts.CountAsync(x => x.QuizId == sessionId));
    }

    [Fact]
    public async Task RealConflict_SettledItemAnsweredWithDifferentOption_Returns409Conflict()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory, FirstLearnerId);

        var (sessionId, questionId) = await StartAsync(client, targetQuestions: 2);

        var first = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: true), 12000));
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);

        var conflict = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: false), 12000));
        Assert.Equal(HttpStatusCode.Conflict, conflict.StatusCode);
        Assert.Equal("CONFLICT", conflict.ErrorCode);
    }

    private static HttpClient CreateClient(PostgresWebApplicationFactory<Program> factory, string learnerId)
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Test-UserId", learnerId);
        return client;
    }

    private static async Task<(Guid SessionId, int QuestionId)> StartAsync(HttpClient client, int targetQuestions)
    {
        var start = await SendAsync(client, HttpMethod.Post, "/api/practice/session/start",
            new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, targetQuestions, "medium"));
        Assert.Equal(HttpStatusCode.OK, start.StatusCode);
        return (
            start.Data.GetProperty("sessionId").GetGuid(),
            start.Data.GetProperty("question").GetProperty("id").GetInt32());
    }

    private static async Task<ApiCall> AnswerCorrectlyAsync(
        PostgresWebApplicationFactory<Program> factory,
        HttpClient client,
        Guid sessionId,
        int questionId)
    {
        return await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: true), 12000));
    }

    private static int NextQuestionId(ApiCall answer)
    {
        var next = answer.Data.GetProperty("nextQuestion");
        Assert.Equal(JsonValueKind.Object, next.ValueKind);
        return next.GetProperty("id").GetInt32();
    }

    private static async Task<int> SessionXpAsync(PostgresWebApplicationFactory<Program> factory, Guid sessionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.PracticeSessions
            .Where(x => x.Id == sessionId)
            .Select(x => x.XpEarned)
            .SingleAsync();
    }

    private static async Task<string> OptionIdAsync(
        PostgresWebApplicationFactory<Program> factory,
        int questionId,
        bool correct)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(x => x.Options)
            .FirstAsync(x => x.Id == questionId);
        return question.Options.First(x => x.IsCorrect == correct).Id.ToString();
    }

    private static async Task<ApiCall> SendAsync(HttpClient client, HttpMethod method, string path, object? body = null)
    {
        using var request = new HttpRequestMessage(method, path)
        {
            Content = body is null ? null : JsonContent.Create(body)
        };
        using var response = await client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        using var document = JsonDocument.Parse(text);
        var root = document.RootElement;
        var data = root.TryGetProperty("data", out var dataElement) ? dataElement.Clone() : default;
        var errorCode = root.TryGetProperty("errorCode", out var codeElement) && codeElement.ValueKind == JsonValueKind.String
            ? codeElement.GetString()
            : null;
        return new ApiCall(response.StatusCode, data, errorCode);
    }

    private sealed record ApiCall(HttpStatusCode StatusCode, JsonElement Data, string? ErrorCode);
}
