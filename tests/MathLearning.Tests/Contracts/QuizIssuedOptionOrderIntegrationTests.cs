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

public sealed class QuizIssuedOptionOrderIntegrationTests : IClassFixture<CustomWebApplicationFactory<Program>>
{
    private static readonly string[] AnswerOnlyFields =
        ["isCorrect", "correctOptionId", "correctAnswer", "explanation", "steps", "mathVisual", "integrityTag"];
    private static readonly string[] OptionFields =
        ["id", "text", "textFormat", "renderMode", "semanticsAltText"];

    private readonly CustomWebApplicationFactory<Program> _factory;
    private readonly HttpClient _client;

    public QuizIssuedOptionOrderIntegrationTests(CustomWebApplicationFactory<Program> factory)
    {
        _factory = factory;
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task Start_LeaksNoAnswerFields_AndOptionsCarryOnlyDisplayFields()
    {
        var subtopicId = await SeedPoolAsync("order-no-leak", questionCount: 2, openAnswer: false);
        var userId = await NewUserAsync("no-leak");

        var response = await PostAsUserAsync(userId, "/api/quiz/start", new { subtopicId, questionCount = 2 });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var raw = await response.Content.ReadAsStringAsync();
        foreach (var field in AnswerOnlyFields)
        {
            Assert.DoesNotContain($"\"{field}\"", raw, StringComparison.OrdinalIgnoreCase);
        }

        var questions = JsonSerializer.Deserialize<JsonElement>(raw).GetProperty("questions").EnumerateArray().ToList();
        Assert.Equal(2, questions.Count);
        foreach (var option in questions.SelectMany(q => q.GetProperty("options").EnumerateArray()))
        {
            Assert.All(option.EnumerateObject().Select(p => p.Name), name => Assert.Contains(name, OptionFields));
        }
    }

    [Fact]
    public async Task Start_OptionsFollowTheStoredIssuedOrder_AndSubmitLeavesItUnchanged()
    {
        var subtopicId = await SeedPoolAsync("order-stored", questionCount: 1, openAnswer: false);
        var userId = await NewUserAsync("stored");
        var started = await StartQuizAsync(userId, subtopicId, questionCount: 1);
        var questionId = started.QuestionIds.Single();

        var stored = await LoadStoredSnapshotAsync(started.QuizId, questionId);
        Assert.Equal(started.OptionIdsByQuestion[questionId], stored.Options.Select(o => o.Id).ToArray());

        var submit = await SubmitAnswerAsync(userId, started.QuizId, questionId, WrongOptionId(stored).ToString());
        Assert.Equal(HttpStatusCode.OK, submit.StatusCode);

        var afterSubmit = await LoadStoredSnapshotAsync(started.QuizId, questionId);
        Assert.Equal(stored.Options.Select(o => o.Id).ToArray(), afterSubmit.Options.Select(o => o.Id).ToArray());
    }

    [Fact]
    public async Task Start_OptionOrderVariesBetweenSessionsOfTheSameQuestion()
    {
        var subtopicId = await SeedPoolAsync("order-vary", questionCount: 1, openAnswer: false);
        var userId = await NewUserAsync("vary");

        var orders = new List<string>();
        for (var attempt = 0; attempt < 8; attempt++)
        {
            var started = await StartQuizAsync(userId, subtopicId, questionCount: 1);
            orders.Add(string.Join(",", started.OptionIdsByQuestion.Values.Single()));
        }

        Assert.True(orders.Distinct().Count() > 1, "Eight sessions issued the same option order.");
    }

    [Fact]
    public async Task Submit_ReturnsTheIssuedCorrectOptionId_ForWrongAndCorrectAnswers()
    {
        var subtopicId = await SeedPoolAsync("order-submit", questionCount: 2, openAnswer: false);
        var userId = await NewUserAsync("submit");
        var started = await StartQuizAsync(userId, subtopicId, questionCount: 2);
        var wrongQuestionId = started.QuestionIds[0];
        var rightQuestionId = started.QuestionIds[1];
        var wrongStored = await LoadStoredSnapshotAsync(started.QuizId, wrongQuestionId);
        var rightStored = await LoadStoredSnapshotAsync(started.QuizId, rightQuestionId);

        // Legacy path: no operation key, so the answer is graded inline.
        var wrong = await ReadJsonAsync(await SubmitAnswerAsync(
            userId, started.QuizId, wrongQuestionId, WrongOptionId(wrongStored).ToString()));
        Assert.False(wrong.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(CorrectOptionId(wrongStored), wrong.GetProperty("correctOptionId").GetInt32());

        var right = await ReadJsonAsync(await SubmitAnswerAsync(
            userId, started.QuizId, rightQuestionId, CorrectOptionId(rightStored).ToString()));
        Assert.True(right.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(CorrectOptionId(rightStored), right.GetProperty("correctOptionId").GetInt32());
    }

    [Fact]
    public async Task Submit_OpenAnswerQuestion_ReturnsNullCorrectOptionId()
    {
        // Quiz start only issues playable questions (two or more options, exactly one correct),
        // so this open-answer session is issued directly to reach the no-option-id branch.
        var subtopicId = await SeedPoolAsync("order-open", questionCount: 1, openAnswer: true);
        var userId = await NewUserAsync("open");
        var quizId = await CreateIssuedSessionAsync(userId, subtopicId);
        var questionId = await QuestionIdInSubtopicAsync(subtopicId);

        var body = await ReadJsonAsync(await SubmitAnswerAsync(userId, quizId, questionId, "ten"));

        Assert.True(body.GetProperty("isCorrect").GetBoolean());
        Assert.Equal(JsonValueKind.Null, body.GetProperty("correctOptionId").ValueKind);
    }

    private async Task<Guid> CreateIssuedSessionAsync(string userId, int subtopicId)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(q => q.Options)
            .Include(q => q.Steps)
            .SingleAsync(q => q.SubtopicId == subtopicId);

        var session = new QuizSession { Id = Guid.NewGuid(), UserId = userId, StartedAt = DateTime.UtcNow };
        session.SetIssuedQuestions([question]);
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id;
    }

    private async Task<int> QuestionIdInSubtopicAsync(int subtopicId)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.Questions.Where(q => q.SubtopicId == subtopicId).Select(q => q.Id).SingleAsync();
    }

    [Fact]
    public async Task Submit_Replay_ReturnsTheSameCorrectOptionId()
    {
        var subtopicId = await SeedPoolAsync("order-replay", questionCount: 1, openAnswer: false);
        var userId = await NewUserAsync("replay");
        var started = await StartQuizAsync(userId, subtopicId, questionCount: 1);
        var questionId = started.QuestionIds.Single();
        var stored = await LoadStoredSnapshotAsync(started.QuizId, questionId);
        var body = BuildAnswerBody(
            started.QuizId,
            questionId,
            CorrectOptionId(stored).ToString(),
            operationId: "order-replay-op",
            idempotencyKey: "order-replay-key");

        var first = await ReadJsonAsync(await PostAsUserAsync(userId, "/api/quiz/answer", body));
        var replayResponse = await PostAsUserAsync(userId, "/api/quiz/answer", body);
        Assert.Equal(HttpStatusCode.OK, replayResponse.StatusCode);
        var replay = await ReadJsonAsync(replayResponse);

        Assert.True(replay.GetProperty("alreadyProcessed").GetBoolean());
        Assert.Equal(CorrectOptionId(stored), first.GetProperty("correctOptionId").GetInt32());
        Assert.Equal(first.GetProperty("correctOptionId").GetInt32(), replay.GetProperty("correctOptionId").GetInt32());
        Assert.Equal(first.GetProperty("isCorrect").GetBoolean(), replay.GetProperty("isCorrect").GetBoolean());
    }

    private static int CorrectOptionId(IssuedQuestionContentSnapshot snapshot) =>
        snapshot.Options.Single(o => o.IsCorrect).Id;

    private static int WrongOptionId(IssuedQuestionContentSnapshot snapshot) =>
        snapshot.Options.First(o => !o.IsCorrect).Id;

    private async Task<StartedQuiz> StartQuizAsync(string userId, int subtopicId, int questionCount)
    {
        var response = await PostAsUserAsync(userId, "/api/quiz/start", new { subtopicId, questionCount });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        var payload = await ReadJsonAsync(response);
        var questionIds = new List<int>();
        var optionIdsByQuestion = new Dictionary<int, int[]>();
        foreach (var question in payload.GetProperty("questions").EnumerateArray())
        {
            var id = question.GetProperty("id").GetInt32();
            questionIds.Add(id);
            optionIdsByQuestion[id] = question.GetProperty("options").EnumerateArray()
                .Select(option => option.GetProperty("id").GetInt32())
                .ToArray();
        }

        return new StartedQuiz(
            Guid.Parse(payload.GetProperty("quizId").GetString()!),
            questionIds,
            optionIdsByQuestion);
    }

    private async Task<IssuedQuestionContentSnapshot> LoadStoredSnapshotAsync(Guid quizId, int questionId)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var session = await db.QuizSessions.AsNoTracking().SingleAsync(s => s.Id == quizId);
        return session.GetIssuedQuestionSnapshot(questionId)
               ?? throw new InvalidOperationException($"No issued snapshot for question {questionId}.");
    }

    private Task<HttpResponseMessage> SubmitAnswerAsync(string userId, Guid quizId, int questionId, string answer) =>
        PostAsUserAsync(userId, "/api/quiz/answer", BuildAnswerBody(quizId, questionId, answer));

    private static object BuildAnswerBody(
        Guid quizId,
        int questionId,
        string answer,
        string? operationId = null,
        string? idempotencyKey = null)
    {
        if (operationId is null || idempotencyKey is null)
        {
            return new { quizId = quizId.ToString(), questionId, answer, timeSpentSeconds = 5 };
        }

        return new
        {
            quizId = quizId.ToString(),
            questionId,
            answer,
            timeSpentSeconds = 5,
            operationId,
            idempotencyKey
        };
    }

    private async Task<HttpResponseMessage> PostAsUserAsync(string userId, string url, object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, url)
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await _client.SendAsync(request);
    }

    private static async Task<JsonElement> ReadJsonAsync(HttpResponseMessage response)
    {
        var json = await response.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<JsonElement>(json);
    }

    private async Task<string> NewUserAsync(string prefix)
    {
        var userId = $"quiz-order-{prefix}-{Guid.NewGuid():N}";
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();

        await userManager.CreateAsync(new IdentityUser { Id = userId, UserName = userId });
        db.UserProfiles.Add(new UserProfile
        {
            UserId = userId,
            Coins = 0,
            Xp = 0,
            Level = 1,
            UpdatedAt = DateTime.UtcNow
        });
        await db.SaveChangesAsync();
        return userId;
    }

    // Multiple-choice questions carry four options with the correct one inserted first (order 1).
    private async Task<int> SeedPoolAsync(string scope, int questionCount, bool openAnswer)
    {
        using var scopeHandle = _factory.Services.CreateScope();
        var db = scopeHandle.ServiceProvider.GetRequiredService<ApiDbContext>();

        var category = new Category($"{scope} category");
        db.Categories.Add(category);
        await db.SaveChangesAsync();

        var topic = new Topic($"{scope} topic", $"{scope} topic description");
        db.Topics.Add(topic);
        await db.SaveChangesAsync();

        var subtopic = new Subtopic($"{scope} subtopic", topic.Id);
        db.Subtopics.Add(subtopic);
        await db.SaveChangesAsync();

        for (var i = 1; i <= questionCount; i++)
        {
            var question = new Question($"{scope} question {i}?", 1, category.Id);
            question.SetSubtopic(subtopic.Id);
            if (openAnswer)
            {
                question.SetType("open_answer");
                question.SetCorrectAnswer("ten");
            }
            else
            {
                question.ReplaceOptions(new[]
                {
                    new QuestionOption($"{scope} {i} A", true, order: 1),
                    new QuestionOption($"{scope} {i} B", false, order: 2),
                    new QuestionOption($"{scope} {i} C", false, order: 3),
                    new QuestionOption($"{scope} {i} D", false, order: 4)
                });
            }

            question.SetPublishState(QuestionPublishStates.Published, "test-fixture", DateTime.UtcNow);
            db.Questions.Add(question);
        }

        await db.SaveChangesAsync();
        return subtopic.Id;
    }

    private sealed record StartedQuiz(
        Guid QuizId,
        IReadOnlyList<int> QuestionIds,
        IReadOnlyDictionary<int, int[]> OptionIdsByQuestion);
}
