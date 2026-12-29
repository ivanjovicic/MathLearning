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
// ApiDbContext concurrently, so every practice answer failed and was reported as 409.
// These run the full HTTP stack on PostgreSQL. The factory keeps the real anti-cheat service.
public sealed class PracticeSessionAntiCheatPostgresTests
{
    private const string LearnerId = "pg-practice-learner";

    [Fact]
    public async Task StartAnswerNextComplete_OnPostgresWithRealAntiCheat_Succeeds()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory);

        var start = await SendAsync(client, HttpMethod.Post, "/api/practice/session/start",
            new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium"));
        Assert.Equal(HttpStatusCode.OK, start.StatusCode);
        var sessionId = start.Data.GetProperty("sessionId").GetGuid();
        var firstQuestionId = start.Data.GetProperty("question").GetProperty("id").GetInt32();

        var first = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(firstQuestionId, await OptionIdAsync(factory, firstQuestionId, correct: true), 12000));
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);
        Assert.True(first.Data.GetProperty("isCorrect").GetBoolean());

        var nextQuestion = first.Data.GetProperty("nextQuestion");
        Assert.Equal(JsonValueKind.Object, nextQuestion.ValueKind);
        var secondQuestionId = nextQuestion.GetProperty("id").GetInt32();
        Assert.NotEqual(firstQuestionId, secondQuestionId);

        var second = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(secondQuestionId, await OptionIdAsync(factory, secondQuestionId, correct: true), 12000));
        Assert.Equal(HttpStatusCode.OK, second.StatusCode);
        Assert.True(second.Data.GetProperty("isCorrect").GetBoolean());

        var complete = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/complete");
        Assert.Equal(HttpStatusCode.OK, complete.StatusCode);
        Assert.Equal("Completed", complete.Data.GetProperty("status").GetString());
    }

    [Fact]
    public async Task ReplayOfSameAnswer_OnPostgres_ReturnsSettledResultWithoutSettlingTwice()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory);

        var start = await SendAsync(client, HttpMethod.Post, "/api/practice/session/start",
            new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium"));
        Assert.Equal(HttpStatusCode.OK, start.StatusCode);
        var sessionId = start.Data.GetProperty("sessionId").GetGuid();
        var questionId = start.Data.GetProperty("question").GetProperty("id").GetInt32();
        var answer = new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: true), 12000);

        var first = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer", answer);
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);

        var replay = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer", answer);
        Assert.Equal(HttpStatusCode.OK, replay.StatusCode);
        Assert.Equal(first.Data.GetProperty("isCorrect").GetBoolean(), replay.Data.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(first.Data.GetProperty("xpEarned").GetInt32(), replay.Data.GetProperty("xpEarned").GetInt32());

        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.Equal(1, await db.QuizAttempts.CountAsync(x => x.QuizId == sessionId));
    }

    [Fact]
    public async Task RealConflict_SettledItemAnsweredWithDifferentOption_Returns409Conflict()
    {
        await using var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new PostgresWebApplicationFactory<Program>(database);
        var client = CreateClient(factory);

        var start = await SendAsync(client, HttpMethod.Post, "/api/practice/session/start",
            new StartPracticeSessionRequest(null, "fractions_basics", 1, 1, 2, "medium"));
        Assert.Equal(HttpStatusCode.OK, start.StatusCode);
        var sessionId = start.Data.GetProperty("sessionId").GetGuid();
        var questionId = start.Data.GetProperty("question").GetProperty("id").GetInt32();

        var first = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: true), 12000));
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);

        var conflict = await SendAsync(client, HttpMethod.Post, $"/api/practice/session/{sessionId}/answer",
            new SubmitPracticeAnswerRequest(questionId, await OptionIdAsync(factory, questionId, correct: false), 12000));
        Assert.Equal(HttpStatusCode.Conflict, conflict.StatusCode);
        Assert.Equal("CONFLICT", conflict.ErrorCode);
    }

    private static HttpClient CreateClient(PostgresWebApplicationFactory<Program> factory)
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Test-UserId", LearnerId);
        return client;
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
