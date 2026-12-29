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

namespace MathLearning.Tests.Contracts;

// A settled classic answer reports the id of the single correct option that graded it.
// The field is omitted (not null) when there is no single correct option, and quiz start never
// carries it, so the correct answer is revealed only after the learner has answered.
public sealed class QuizSubmitCorrectOptionIdIntegrationTests : IClassFixture<CustomWebApplicationFactory<Program>>
{
    private const int SubtopicId = 1;
    private readonly CustomWebApplicationFactory<Program> _factory;
    private readonly HttpClient _client;

    public QuizSubmitCorrectOptionIdIntegrationTests(CustomWebApplicationFactory<Program> factory)
    {
        _factory = factory;
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task WrongAnswer_ReturnsCorrectOptionId_AfterSettlement()
    {
        var seeded = await SeedMultipleChoiceAsync();
        var userId = NewUserId("wrong");
        await EnsureUserAsync(userId);
        var quizId = await CreateIssuedSessionAsync(userId, seeded.QuestionId);

        var body = await AnswerOkAsync(userId, AnswerPayload(
            quizId, seeded.QuestionId, seeded.WrongOptionId.ToString(), "wrong-op", "wrong-key"));

        Assert.False(body.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(seeded.CorrectOptionId, body.GetProperty("correctOptionId").GetInt32());
    }

    [Fact]
    public async Task CorrectAnswer_ReturnsSameCorrectOptionId()
    {
        var seeded = await SeedMultipleChoiceAsync();
        var userId = NewUserId("correct");
        await EnsureUserAsync(userId);
        var quizId = await CreateIssuedSessionAsync(userId, seeded.QuestionId);

        var body = await AnswerOkAsync(userId, AnswerPayload(
            quizId, seeded.QuestionId, seeded.CorrectOptionId.ToString(), "correct-op", "correct-key"));

        Assert.True(body.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(seeded.CorrectOptionId, body.GetProperty("correctOptionId").GetInt32());
    }

    [Fact]
    public async Task Replay_ReturnsSameCorrectOptionId_WithoutSettlingAgain()
    {
        var seeded = await SeedMultipleChoiceAsync();
        var userId = NewUserId("replay");
        await EnsureUserAsync(userId);
        var quizId = await CreateIssuedSessionAsync(userId, seeded.QuestionId);
        var payload = AnswerPayload(quizId, seeded.QuestionId, seeded.WrongOptionId.ToString(), "replay-op", "replay-key");

        var first = await AnswerOkAsync(userId, payload);
        var replay = await AnswerOkAsync(userId, payload);

        Assert.True(replay.GetProperty("alreadyProcessed").GetBoolean());
        Assert.Equal(seeded.CorrectOptionId, first.GetProperty("correctOptionId").GetInt32());
        Assert.Equal(seeded.CorrectOptionId, replay.GetProperty("correctOptionId").GetInt32());
        Assert.Equal(
            first.GetProperty("totalXp").GetInt32(),
            replay.GetProperty("totalXp").GetInt32());
    }

    [Fact]
    public async Task OpenAnswerQuestion_OmitsCorrectOptionId()
    {
        var questionId = await SeedOpenAnswerAsync();
        var userId = NewUserId("open");
        await EnsureUserAsync(userId);
        var quizId = await CreateIssuedSessionAsync(userId, questionId);

        var body = await AnswerOkAsync(userId, AnswerPayload(quizId, questionId, "42", "open-op", "open-key"));

        Assert.True(body.GetProperty("isCorrect").GetBoolean());
        Assert.False(body.TryGetProperty("correctOptionId", out _));
    }

    [Fact]
    public async Task QuizStart_NeverCarriesCorrectOptionId()
    {
        await SeedMultipleChoiceAsync();
        var userId = NewUserId("start");
        await EnsureUserAsync(userId);

        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/start")
        {
            Content = new StringContent(
                JsonSerializer.Serialize(new { subtopicId = SubtopicId, questionCount = 1 }),
                Encoding.UTF8,
                "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        using var response = await _client.SendAsync(request);
        var json = await response.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.DoesNotContain("correctOptionId", json, StringComparison.OrdinalIgnoreCase);
    }

    private async Task<(int QuestionId, int CorrectOptionId, int WrongOptionId)> SeedMultipleChoiceAsync()
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = new Question("Koliko je 7 × 8?", 2, 1, "Sedam redova po osam.");
        question.SetSubtopic(SubtopicId);
        question.SetType("multiple_choice");
        question.SetCorrectAnswer("56");
        question.ReplaceOptions([new QuestionOption("56", true, 0), new QuestionOption("54", false, 1)]);
        question.SetCurrentVersionNumber(1);
        question.SetPublishState(QuestionPublishStates.Published, "fixture", DateTime.UtcNow);
        db.Questions.Add(question);
        await db.SaveChangesAsync();

        return (
            question.Id,
            question.Options.Single(x => x.IsCorrect).Id,
            question.Options.Single(x => !x.IsCorrect).Id);
    }

    private async Task<int> SeedOpenAnswerAsync()
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = new Question("Koliko je 6 × 7?", 2, 1, "Šest puta sedam.");
        question.SetSubtopic(SubtopicId);
        question.SetType("open_answer");
        question.SetCorrectAnswer("42");
        question.SetCurrentVersionNumber(1);
        question.SetPublishState(QuestionPublishStates.Published, "fixture", DateTime.UtcNow);
        db.Questions.Add(question);
        await db.SaveChangesAsync();
        return question.Id;
    }

    private async Task<Guid> CreateIssuedSessionAsync(string userId, int questionId)
    {
        var session = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow
        };
        session.SetIssuedQuestionIds([questionId]);

        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id;
    }

    private static object AnswerPayload(
        Guid quizId,
        int questionId,
        string answer,
        string operationId,
        string idempotencyKey) => new
        {
            quizId = quizId.ToString(),
            questionId,
            answer,
            timeSpentSeconds = 4,
            operationId,
            idempotencyKey
        };

    private async Task<JsonElement> AnswerOkAsync(string userId, object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/answer")
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        using var response = await _client.SendAsync(request);
        var json = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"Expected OK but got {response.StatusCode}: {json}");
        return JsonSerializer.Deserialize<JsonElement>(json);
    }

    private static string NewUserId(string prefix) => $"quiz-correct-{prefix}-{Guid.NewGuid():N}";

    private async Task EnsureUserAsync(string userId)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();

        if (await userManager.FindByIdAsync(userId) is null)
        {
            await userManager.CreateAsync(new IdentityUser { Id = userId, UserName = userId });
        }

        if (!await db.UserProfiles.AnyAsync(x => x.UserId == userId))
        {
            db.UserProfiles.Add(new UserProfile
            {
                UserId = userId,
                Coins = 0,
                Xp = 0,
                Level = 1,
                UpdatedAt = DateTime.UtcNow
            });
            await db.SaveChangesAsync();
        }
    }
}
