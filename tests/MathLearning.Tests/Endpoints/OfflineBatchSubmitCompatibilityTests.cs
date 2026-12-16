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

public sealed class OfflineBatchSubmitCompatibilityTests : IClassFixture<CustomWebApplicationFactory<Program>>
{
    private readonly HttpClient _client;
    private readonly CustomWebApplicationFactory<Program> _factory;

    public OfflineBatchSubmitCompatibilityTests(CustomWebApplicationFactory<Program> factory)
    {
        _factory = factory;
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task OfflineSubmit_ReplayWithIssuedSession_DoesNotDoubleAwardXp()
    {
        var userId = NewUserId("offline-submit");
        await EnsureUserAsync(userId);
        var sessionId = await CreateIssuedSessionAsync(userId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();

        var answeredAt = DateTime.UtcNow.AddMinutes(-10);
        var payload = BuildCanonicalPayload(
            sessionId,
            answers:
            [
                BuildAnswer(1, correctAnswer, timeSpent: 5, answeredAt: answeredAt)
            ]);

        var first = await PostAsUserAsync(userId, "/api/quiz/offline-submit", payload);
        await AssertOkAsync(first);
        var firstJson = await ReadJsonAsync(first);
        Assert.Equal(1, firstJson.GetProperty("importedCount").GetInt32());

        var replay = await PostAsUserAsync(userId, "/api/quiz/offline-submit", payload);
        await AssertOkAsync(replay);
        var replayJson = await ReadJsonAsync(replay);
        Assert.Equal(0, replayJson.GetProperty("importedCount").GetInt32());
        Assert.Equal(firstJson.GetProperty("newXp").GetInt32(), replayJson.GetProperty("newXp").GetInt32());

        await AssertSingleSessionAndAnswerAsync(userId);
    }

    [Theory]
    [InlineData("quizId")]
    [InlineData("batchId")]
    [InlineData("operationId")]
    public async Task BatchSubmit_LegacyKeys_ReplayWithoutDoubleAwardingXp(string legacyFieldName)
    {
        var userId = NewUserId($"batch-{legacyFieldName}");
        await EnsureUserAsync(userId);
        var sessionId = await CreateIssuedSessionAsync(userId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();

        var answeredAt = DateTime.UtcNow.AddMinutes(-20);
        var payload = BuildLegacyPayload(
            legacyFieldName,
            sessionId,
            [
                BuildAnswer(1, correctAnswer, timeSpent: 7, answeredAt: answeredAt)
            ]);

        var first = await PostAsUserAsync(userId, "/api/quiz/batch-submit", payload);
        await AssertOkAsync(first);
        var firstJson = await ReadJsonAsync(first);
        Assert.Equal(1, firstJson.GetProperty("importedCount").GetInt32());

        var replay = await PostAsUserAsync(userId, "/api/quiz/batch-submit", payload);
        await AssertOkAsync(replay);
        var replayJson = await ReadJsonAsync(replay);
        Assert.Equal(0, replayJson.GetProperty("importedCount").GetInt32());
        Assert.Equal(firstJson.GetProperty("newXp").GetInt32(), replayJson.GetProperty("newXp").GetInt32());

        await AssertSingleSessionAndAnswerAsync(userId);
    }

    [Fact]
    public async Task BatchSubmit_DuplicateAnswers_AreCollapsedToOneImport()
    {
        var userId = NewUserId("batch-mixed");
        await EnsureUserAsync(userId);
        var sessionId = await CreateIssuedSessionAsync(userId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();

        var answeredAt = DateTime.UtcNow.AddMinutes(-30);
        var payload = BuildLegacyPayload(
            "batchId",
            sessionId,
            [
                BuildAnswer(1, correctAnswer, timeSpent: 6, answeredAt: answeredAt),
                BuildAnswer(1, correctAnswer, timeSpent: 6, answeredAt: answeredAt)
            ]);

        var response = await PostAsUserAsync(userId, "/api/quiz/batch-submit", payload);
        await AssertOkAsync(response);
        var json = await ReadJsonAsync(response);
        Assert.Equal(1, json.GetProperty("importedCount").GetInt32());

        await AssertSingleSessionAndAnswerAsync(userId);
    }

    [Fact]
    public async Task OfflineSubmit_WithoutOwnedIssuedSession_IsRejectedWithoutSettlement()
    {
        var userId = NewUserId("missing-issued-session");
        await EnsureUserAsync(userId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();
        var payload = BuildCanonicalPayload(
            Guid.NewGuid().ToString(),
            [BuildAnswer(1, correctAnswer, timeSpent: 5, answeredAt: DateTime.UtcNow)]);

        var response = await PostAsUserAsync(userId, "/api/quiz/offline-submit", payload);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        var json = await ReadJsonAsync(response);
        Assert.Equal("QUIZ_SESSION_NOT_FOUND", json.GetProperty("errorCode").GetString());
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await db.QuizSessions.AnyAsync(x => x.UserId == userId));
        Assert.False(await db.UserAnswers.AnyAsync(x => x.UserId == userId));
        Assert.False(await db.UserQuestionStats.AnyAsync(x => x.UserId == userId));
        Assert.Equal(0, await db.UserProfiles.Where(x => x.UserId == userId).Select(x => x.Xp).SingleOrDefaultAsync());
    }

    [Fact]
    public async Task OfflineSubmit_ForeignIssuedSession_IsRejectedWithoutSettlement()
    {
        var ownerUserId = NewUserId("foreign-session-owner");
        var callerUserId = NewUserId("foreign-session-caller");
        await EnsureUserAsync(ownerUserId);
        await EnsureUserAsync(callerUserId);
        var sessionId = await CreateIssuedSessionAsync(ownerUserId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();
        var payload = BuildCanonicalPayload(
            sessionId,
            [BuildAnswer(1, correctAnswer, timeSpent: 5, answeredAt: DateTime.UtcNow.AddMinutes(-1))]);

        var response = await PostAsUserAsync(callerUserId, "/api/quiz/offline-submit", payload);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        var json = await ReadJsonAsync(response);
        Assert.Equal("QUIZ_SESSION_NOT_FOUND", json.GetProperty("errorCode").GetString());
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.Equal(1, await db.QuizSessions.CountAsync(x => x.UserId == ownerUserId));
        Assert.False(await db.QuizSessions.AnyAsync(x => x.UserId == callerUserId));
        Assert.False(await db.UserAnswers.AnyAsync(x => x.UserId == ownerUserId || x.UserId == callerUserId));
        Assert.False(await db.UserQuestionStats.AnyAsync(x => x.UserId == callerUserId));
        Assert.Equal(0, await db.UserProfiles.Where(x => x.UserId == callerUserId).Select(x => x.Xp).SingleOrDefaultAsync());
    }

    [Fact]
    public async Task OfflineSubmit_LegacyIdOnlySession_IsRejectedWithoutSettlement()
    {
        var userId = NewUserId("legacy-id-only-session");
        await EnsureUserAsync(userId);
        var sessionId = Guid.NewGuid();
        using (var scope = _factory.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
            var legacySession = new QuizSession
            {
                Id = sessionId,
                UserId = userId,
                StartedAt = DateTime.UtcNow.AddMinutes(-5)
            };
            legacySession.SetIssuedQuestionIds([1]);
            db.QuizSessions.Add(legacySession);
            await db.SaveChangesAsync();
        }

        var correctAnswer = await GetCorrectAnswerTokenAsync();
        var payload = BuildCanonicalPayload(
            sessionId.ToString(),
            [BuildAnswer(1, correctAnswer, timeSpent: 5, answeredAt: DateTime.UtcNow.AddMinutes(-1))]);

        var response = await PostAsUserAsync(userId, "/api/quiz/offline-submit", payload);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        var json = await ReadJsonAsync(response);
        Assert.Equal("QUIZ_SESSION_NOT_FOUND", json.GetProperty("errorCode").GetString());
        using var verificationScope = _factory.Services.CreateScope();
        var verificationDb = verificationScope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await verificationDb.UserAnswers.AnyAsync(x => x.UserId == userId));
        Assert.False(await verificationDb.UserQuestionStats.AnyAsync(x => x.UserId == userId));
        Assert.Equal(0, await verificationDb.UserProfiles.Where(x => x.UserId == userId).Select(x => x.Xp).SingleOrDefaultAsync());
    }

    [Fact]
    public async Task OfflineSubmit_GradesAgainstIssuedQuestionVersionAfterQuestionChanges()
    {
        var userId = NewUserId("issued-version");
        await EnsureUserAsync(userId);
        var sessionId = await CreateIssuedSessionAsync(userId);
        var oldCorrectOptionId = await GetCorrectOptionIdAsync();
        var answeredAt = DateTime.UtcNow.AddMinutes(-1);

        using (var sessionScope = _factory.Services.CreateScope())
        {
            var db = sessionScope.ServiceProvider.GetRequiredService<ApiDbContext>();
            var session = await db.QuizSessions.SingleAsync(x => x.Id == Guid.Parse(sessionId));
            var snapshot = session.GetIssuedQuestionSnapshot(1);
            Assert.True(session.HasIssuedQuestion(1));
            Assert.NotNull(snapshot);
            Assert.True(snapshot!.VersionNumber > 0);
            Assert.Equal(1, snapshot.Options.Count(x => x.IsCorrect));
            Assert.True(snapshot.Options.Single(x => x.IsCorrect).Id > 0);
        }

        using (var scope = _factory.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
            var question = await db.Questions.Include(x => x.Options).SingleAsync(x => x.Id == 1);
            var nextCorrectOption = question.Options.First(x => x.Id != oldCorrectOptionId);
            foreach (var option in question.Options)
                option.Update(option.Text, option.Id == nextCorrectOption.Id, option.Order);
            question.SetCorrectOptionId(nextCorrectOption.Id);
            question.SetCurrentVersionNumber(question.CurrentVersionNumber + 1);
            await db.SaveChangesAsync();
        }

        var response = await PostAsUserAsync(
            userId,
            "/api/quiz/offline-submit",
            BuildCanonicalPayload(
                sessionId,
                [BuildAnswer(1, oldCorrectOptionId.ToString(), 5, answeredAt)]));

        await AssertOkAsync(response);
        var json = await ReadJsonAsync(response);
        Assert.Equal(1, json.GetProperty("importedCount").GetInt32());
        using var verificationScope = _factory.Services.CreateScope();
        var verificationDb = verificationScope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var answer = await verificationDb.UserAnswers.SingleAsync(x => x.UserId == userId && x.QuestionId == 1);
        Assert.True(answer.IsCorrect);
    }

    [Fact]
    public async Task BatchSubmit_QuestionNotIssuedInSession_RejectsWholeBatchWithoutSettlement()
    {
        var userId = NewUserId("unissued-question");
        await EnsureUserAsync(userId);
        var sessionId = await CreateIssuedSessionAsync(userId);
        var correctAnswer = await GetCorrectAnswerTokenAsync();
        var payload = BuildLegacyPayload(
            "batchId",
            sessionId,
            [
                BuildAnswer(1, correctAnswer, 5, DateTime.UtcNow.AddMinutes(-2)),
                BuildAnswer(999_999, "42", 4, DateTime.UtcNow.AddMinutes(-1))
            ]);

        var response = await PostAsUserAsync(userId, "/api/quiz/batch-submit", payload);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        var json = await ReadJsonAsync(response);
        Assert.Equal("QUIZ_SESSION_NOT_FOUND", json.GetProperty("errorCode").GetString());
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await db.UserAnswers.AnyAsync(x => x.UserId == userId));
        Assert.False(await db.UserQuestionStats.AnyAsync(x => x.UserId == userId));
        var profile = await db.UserProfiles.SingleAsync(x => x.UserId == userId);
        Assert.Equal(0, profile.Xp);
    }

    private static Dictionary<string, object?> BuildCanonicalPayload(string sessionId, IReadOnlyList<object> answers)
        => new()
        {
            ["sessionId"] = sessionId,
            ["answers"] = answers
        };

    private static Dictionary<string, object?> BuildLegacyPayload(
        string fieldName,
        string fieldValue,
        IReadOnlyList<object> answers)
    {
        var payload = new Dictionary<string, object?>
        {
            ["answers"] = answers
        };

        payload[fieldName] = fieldValue;
        return payload;
    }

    private static Dictionary<string, object?> BuildAnswer(
        int questionId,
        string answer,
        int timeSpent,
        DateTime answeredAt)
        => new()
        {
            ["questionId"] = questionId,
            ["answer"] = answer,
            ["timeSpent"] = timeSpent,
            ["isCorrectOffline"] = true,
            ["answeredAt"] = answeredAt.ToString("O")
        };

    private async Task AssertSingleSessionAndAnswerAsync(string userId)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();

        Assert.Equal(1, await db.QuizSessions.CountAsync(x => x.UserId == userId));
        Assert.Equal(1, await db.UserAnswers.CountAsync(x => x.UserId == userId));

        var stat = await db.UserQuestionStats.SingleAsync(x => x.UserId == userId && x.QuestionId == 1);
        Assert.Equal(1, stat.Attempts);
        Assert.Equal(1, stat.CorrectAttempts);
    }

    private async Task<string> GetCorrectAnswerTokenAsync(int questionId = 1)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();

        var question = await db.Questions
            .Include(q => q.Options)
            .SingleAsync(q => q.Id == questionId);

        var correctOption = question.Options.First(o => o.IsCorrect);
        return correctOption.Id > 0
            ? correctOption.Id.ToString()
            : question.CorrectAnswer ?? throw new InvalidOperationException($"Question {questionId} has no correct answer");
    }

    private async Task<int> GetCorrectOptionIdAsync(int questionId = 1)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions.Include(x => x.Options).SingleAsync(x => x.Id == questionId);
        return question.Options.Single(x => x.IsCorrect).Id;
    }

    private async Task<string> CreateIssuedSessionAsync(string userId, int questionId = 1)
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(x => x.Options)
            .Include(x => x.Steps)
            .SingleAsync(x => x.Id == questionId);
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

    private async Task<HttpResponseMessage> PostAsUserAsync(string userId, string url, object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, url)
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await _client.SendAsync(request);
    }

    private static async Task AssertOkAsync(HttpResponseMessage response)
    {
        if (response.StatusCode != HttpStatusCode.OK)
        {
            var body = await response.Content.ReadAsStringAsync();
            Assert.Fail($"Expected OK but got {response.StatusCode}: {body}");
        }
    }

    private static async Task<JsonElement> ReadJsonAsync(HttpResponseMessage response)
    {
        var json = await response.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<JsonElement>(json);
    }

    private static string NewUserId(string prefix) => $"offline-batch-{prefix}-{Guid.NewGuid():N}";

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
