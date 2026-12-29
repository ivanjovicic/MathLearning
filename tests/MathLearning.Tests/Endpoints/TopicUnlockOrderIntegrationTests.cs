using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using MathLearning.Api.Services;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace MathLearning.Tests.Endpoints;

// Topics unlock in the configured order (Progress:TopicOrder). The first topic is open. The next topic
// opens at 60% accuracy on the previous playable topic. A pupil who already answered in a topic keeps it open.
public sealed class TopicUnlockOrderIntegrationTests
{
    [Fact]
    public async Task ConfiguredOrder_OpensFirstTopic_AndLocksNextWithTheGateNamed()
    {
        using var factory = CreateFactory();
        var algebra = await SeedTopicAsync(factory, "order-algebra", playableQuestions: 2);
        var arithmetic = await SeedTopicAsync(factory, "order-arithmetic", playableQuestions: 2);
        SetOrder(factory, arithmetic.TopicId, algebra.TopicId);
        var pupil = NewPupil();

        var topics = await GetTopicsAsync(factory, pupil);

        var first = Find(topics, arithmetic.TopicId);
        Assert.True(first.Unlocked);
        Assert.Null(first.UnlockAfterTopicName);
        Assert.Null(first.UnlockAccuracy);

        var second = Find(topics, algebra.TopicId);
        Assert.False(second.Unlocked);
        Assert.Equal(arithmetic.Name, second.UnlockAfterTopicName);
        Assert.Equal(60.0, second.UnlockAccuracy);

        Assert.True(IndexOf(topics, arithmetic.TopicId) < IndexOf(topics, algebra.TopicId));

        var subtopics = await GetJsonAsync(factory, pupil, $"/api/progress/topics/{algebra.TopicId}/subtopics");
        Assert.False(subtopics.EnumerateArray().First().GetProperty("unlocked").GetBoolean());
    }

    [Fact]
    public async Task GateAccuracy_AtSixtyPercent_OpensNextTopic_AndBelowItStaysLocked()
    {
        using var factory = CreateFactory();
        var algebra = await SeedTopicAsync(factory, "gate-algebra", playableQuestions: 2);
        var arithmetic = await SeedTopicAsync(factory, "gate-arithmetic", playableQuestions: 2);
        SetOrder(factory, arithmetic.TopicId, algebra.TopicId);

        var atGate = NewPupil();
        await SeedStatsAsync(factory, atGate, arithmetic.QuestionIds[0], attempts: 10, correct: 6);
        var open = Find(await GetTopicsAsync(factory, atGate), algebra.TopicId);
        Assert.True(open.Unlocked);
        Assert.Null(open.UnlockAfterTopicName);

        var belowGate = NewPupil();
        await SeedStatsAsync(factory, belowGate, arithmetic.QuestionIds[0], attempts: 10, correct: 5);
        var locked = Find(await GetTopicsAsync(factory, belowGate), algebra.TopicId);
        Assert.False(locked.Unlocked);
        Assert.Equal(arithmetic.Name, locked.UnlockAfterTopicName);
    }

    [Fact]
    public async Task PupilWithAnswersInALockedTopic_KeepsThatTopicOpen()
    {
        using var factory = CreateFactory();
        var algebra = await SeedTopicAsync(factory, "keep-algebra", playableQuestions: 2);
        var arithmetic = await SeedTopicAsync(factory, "keep-arithmetic", playableQuestions: 2);
        SetOrder(factory, arithmetic.TopicId, algebra.TopicId);

        // Algebra is locked by progress here: the gate topic (arithmetic) has no accuracy yet.
        var pupil = NewPupil();
        await SeedStatsAsync(factory, pupil, algebra.QuestionIds[0], attempts: 2, correct: 0);

        var topic = Find(await GetTopicsAsync(factory, pupil), algebra.TopicId);
        Assert.True(topic.Unlocked);
        Assert.Null(topic.UnlockAfterTopicName);
    }

    [Fact]
    public async Task TopicMissingFromTheOrder_StillListed_AfterTheConfiguredTopics()
    {
        using var factory = CreateFactory();
        var algebra = await SeedTopicAsync(factory, "unlisted-algebra", playableQuestions: 2);
        var arithmetic = await SeedTopicAsync(factory, "unlisted-arithmetic", playableQuestions: 2);
        SetOrder(factory, arithmetic.TopicId);

        var topics = await GetTopicsAsync(factory, NewPupil());

        Assert.Equal(arithmetic.TopicId, topics[0].TopicId);
        Assert.True(topics[0].Unlocked);
        Assert.True(IndexOf(topics, algebra.TopicId) > 0);
    }

    private static string NewPupil() => $"pupil-{Guid.NewGuid():N}";

    private static WebApplicationFactory<Program> CreateFactory() =>
        new CustomWebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            builder.ConfigureTestServices(services =>
            {
                services.RemoveAll<ITopicProgressOrder>();
                services.AddSingleton<MutableTopicProgressOrder>();
                services.AddSingleton<ITopicProgressOrder>(sp => sp.GetRequiredService<MutableTopicProgressOrder>());
            }));

    private static void SetOrder(WebApplicationFactory<Program> factory, params int[] topicIds) =>
        factory.Services.GetRequiredService<MutableTopicProgressOrder>().Set(topicIds);

    private static async Task<TopicRow[]> GetTopicsAsync(WebApplicationFactory<Program> factory, string userId)
    {
        var json = await GetJsonAsync(factory, userId, "/api/progress/topics");
        return JsonSerializer.Deserialize<TopicRow[]>(json.GetRawText(), JsonOptions)!;
    }

    private static async Task<JsonElement> GetJsonAsync(WebApplicationFactory<Program> factory, string userId, string path)
    {
        using var client = factory.CreateClient();
        using var request = new HttpRequestMessage(HttpMethod.Get, path);
        request.Headers.Add("X-Test-UserId", userId);
        var response = await client.SendAsync(request);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }

    private static TopicRow Find(TopicRow[] topics, int topicId) =>
        Assert.Single(topics, topic => topic.TopicId == topicId);

    private static int IndexOf(TopicRow[] topics, int topicId) =>
        Array.FindIndex(topics, topic => topic.TopicId == topicId);

    private static async Task<SeededTopic> SeedTopicAsync(
        WebApplicationFactory<Program> factory,
        string name,
        int playableQuestions)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();

        var category = new Category($"{name}-category");
        db.Categories.Add(category);
        await db.SaveChangesAsync();

        var topic = new Topic(name, $"{name} description");
        db.Topics.Add(topic);
        await db.SaveChangesAsync();

        var subtopic = new Subtopic($"{name}-subtopic", topic.Id);
        db.Subtopics.Add(subtopic);
        await db.SaveChangesAsync();

        var questions = new List<Question>();
        for (var i = 1; i <= playableQuestions; i++)
        {
            var question = new Question($"{name} question {i}?", 1, category.Id);
            question.SetSubtopic(subtopic.Id);
            question.ReplaceOptions(new[]
            {
                new QuestionOption($"A{i}", true, order: 1),
                new QuestionOption($"B{i}", false, order: 2)
            });
            question.SetPublishState(QuestionPublishStates.Published, "test-fixture", DateTime.UtcNow);
            db.Questions.Add(question);
            questions.Add(question);
        }

        await db.SaveChangesAsync();
        return new SeededTopic(topic.Id, name, questions.Select(q => q.Id).ToArray());
    }

    private static async Task SeedStatsAsync(
        WebApplicationFactory<Program> factory,
        string userId,
        int questionId,
        int attempts,
        int correct)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        if (await userManager.FindByIdAsync(userId) is null)
        {
            await userManager.CreateAsync(new IdentityUser { Id = userId, UserName = $"{userId}-login" });
        }

        db.UserQuestionStats.Add(new UserQuestionStat
        {
            UserId = userId,
            QuestionId = questionId,
            Attempts = attempts,
            CorrectAttempts = correct,
            LastAttemptAt = DateTime.UtcNow
        });
        await db.SaveChangesAsync();
    }

    private static readonly JsonSerializerOptions JsonOptions = new() { PropertyNameCaseInsensitive = true };

    private sealed record SeededTopic(int TopicId, string Name, int[] QuestionIds);

    private sealed record TopicRow(
        int TopicId,
        string Name,
        double Accuracy,
        bool Unlocked,
        int PlayableQuestionCount,
        bool CanStartQuiz,
        string? UnlockAfterTopicName,
        double? UnlockAccuracy);
}
