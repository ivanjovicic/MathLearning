using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.Idempotency;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Factory = MathLearning.Tests.Endpoints.ProgressSyncIntegrationTests.ProgressSyncWebApplicationFactory;

namespace MathLearning.Tests.Endpoints;

// HTTP contract probes against the real endpoint and an isolated EF in-memory store.
// These do not establish PostgreSQL concurrency guarantees.
public sealed class MobileProgressContractProbeTests : IClassFixture<Factory>
{
    private readonly Factory factory;
    private readonly HttpClient client;

    public MobileProgressContractProbeTests(Factory factory)
    {
        this.factory = factory;
        client = factory.CreateClient();
    }

    [Fact]
    public async Task CapturedMobileBody_IsRejectedWithoutWritingProgress()
    {
        var user = await CreateUserAsync();
        var path = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory,
            "../../../Fixtures/progress_mobile_capture.json"));
        var body = await File.ReadAllTextAsync(path);
        var response = await PostAsync(user, body);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("progress_sync_device_required", (await JsonAsync(response)).GetProperty("errorCode").GetString());
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await db.UserDailyStats.AnyAsync(x => x.UserId == user));
        Assert.False(await db.IdempotencyLedgers.AnyAsync(x => x.UserId == user));
    }

    [Theory]
    [InlineData("first")]
    [InlineData("offline-reconnect")]
    [InlineData("duplicate")]
    [InlineData("response-loss")]
    [InlineData("restart")]
    [InlineData("cross-batch")]
    public async Task SettledEvidence_ReplayDoesNotCompleteDayTwice(string scenario)
    {
        var e = await SeedAsync();
        var request = Body(e, "original");
        var first = await PostAsync(e.User, request);
        Assert.Equal(HttpStatusCode.OK, first.StatusCode);
        var firstJson = await JsonAsync(first);
        Assert.False(firstJson.GetProperty("alreadyProcessed").GetBoolean());
        if (scenario != "first")
        {
            // Response loss/restart replay the same durable request. A new batch has a new key.
            var replay = await PostAsync(e.User, scenario == "cross-batch" ? Body(e, "other-batch") : request);
            Assert.Equal(HttpStatusCode.OK, replay.StatusCode);
            Assert.True((await JsonAsync(replay)).GetProperty("alreadyProcessed").GetBoolean());
        }
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.Equal(1, await db.UserDailyStats.CountAsync(x => x.UserId == e.User && x.Completed));
        Assert.Equal(1, await db.UserAnswers.CountAsync(x => x.UserId == e.User));
    }

    [Fact]
    public async Task ForeignAccount_CannotUseSettledEvidence()
    {
        var e = await SeedAsync();
        var other = await CreateUserAsync();
        await AddDeviceAsync(other, e.Device);
        var response = await PostAsync(other, Body(e, "foreign"));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("progress_sync_evidence_scope_mismatch", (await JsonAsync(response)).GetProperty("errorCode").GetString());
    }

    [Fact]
    public async Task DifferentDevice_CannotUseFirstDevicesQuizEvidence()
    {
        var e = await SeedAsync();
        var secondDevice = Guid.NewGuid().ToString();
        await AddDeviceAsync(e.User, secondDevice);
        var response = await PostAsync(e.User, Body(e with { Device = secondDevice }, "second-device"));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("progress_sync_evidence_scope_mismatch", (await JsonAsync(response)).GetProperty("errorCode").GetString());
    }

    [Fact]
    public async Task ExtraSnapshotRevision_IsNotAcknowledgedOrApplied()
    {
        var e = await SeedAsync();
        var response = await PostAsync(e.User, Body(e, "new", 100));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var json = await JsonAsync(response);
        Assert.False(json.TryGetProperty("progressRevision", out _));
        Assert.False(json.TryGetProperty("acknowledgedEventIds", out _));
        var older = await PostAsync(e.User, Body(e, "old", 1));
        Assert.Equal(HttpStatusCode.OK, older.StatusCode);
        Assert.True((await JsonAsync(older)).GetProperty("alreadyProcessed").GetBoolean());
    }

    [Fact]
    public async Task InvalidReference_RejectsWholeBatchWithoutPartialAcknowledgement()
    {
        var e = await SeedAsync();
        var body = JsonSerializer.Serialize(new { operationId = Guid.NewGuid(), deviceId = e.Device,
            quizOperationIds = new[] { e.Operation, Guid.NewGuid() } });
        var response = await PostAsync(e.User, body);
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("progress_sync_evidence_scope_mismatch", (await JsonAsync(response)).GetProperty("errorCode").GetString());
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.False(await db.UserDailyStats.AnyAsync(x => x.UserId == e.User));
    }

    [Fact]
    public async Task MalformedGuid_IsRejectedByBinding()
    {
        var user = await CreateUserAsync();
        var response = await PostAsync(user, "{\"operationId\":\"x\",\"deviceId\":\"d\",\"quizOperationIds\":[\"invalid\"]}");
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task ConcurrentReplay_IsObservedAgainstIsolatedStore()
    {
        var e = await SeedAsync();
        var body = Body(e, "concurrent");
        var results = await Task.WhenAll(PostAsync(e.User, body), PostAsync(e.User, body));
        Assert.All(results, r => Assert.Contains(r.StatusCode, new[] { HttpStatusCode.OK, HttpStatusCode.Conflict }));
        Assert.Contains(results, r => r.StatusCode == HttpStatusCode.OK);
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        Assert.Equal(1, await db.UserDailyStats.CountAsync(x => x.UserId == e.User && x.Completed));
    }

    private sealed record Evidence(string User, string Device, Guid Operation);

    private static string Body(Evidence e, string key, int revision = 0) => JsonSerializer.Serialize(new {
        operationId = key, idempotencyKey = key, deviceId = e.Device,
        quizOperationIds = new[] { e.Operation }, progressRevision = revision, xp = 999999 });

    private async Task<HttpResponseMessage> PostAsync(string user, string body)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/progress/sync") {
            Content = new StringContent(body, Encoding.UTF8, "application/json") };
        request.Headers.Add("X-Test-UserId", user);
        return await client.SendAsync(request);
    }

    private static async Task<JsonElement> JsonAsync(HttpResponseMessage response) =>
        JsonDocument.Parse(await response.Content.ReadAsStringAsync()).RootElement.Clone();

    private async Task<string> CreateUserAsync()
    {
        var user = $"contract-{Guid.NewGuid():N}";
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        db.Users.Add(new IdentityUser { Id = user, UserName = user, Email = $"{user}@example.test" });
        db.UserProfiles.Add(new UserProfile { UserId = user, Username = user, DisplayName = user,
            Level = 1, CreatedAt = DateTime.UtcNow, UpdatedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();
        return user;
    }

    private async Task AddDeviceAsync(string user, string device)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        db.SyncDevices.Add(new SyncDevice { UserId = user, DeviceId = device, DeviceName = "Synthetic",
            Platform = "test", AppVersion = "test", SecretKey = "synthetic", Status = SyncDeviceStatuses.Active,
            RegisteredAtUtc = DateTime.UtcNow, LastSeenAtUtc = DateTime.UtcNow });
        await db.SaveChangesAsync();
    }

    private async Task<Evidence> SeedAsync()
    {
        var user = await CreateUserAsync();
        var device = Guid.NewGuid().ToString();
        await AddDeviceAsync(user, device);
        var operation = Guid.NewGuid();
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions.Include(x => x.Options).FirstAsync(x => x.Id == 1);
        var session = Guid.NewGuid();
        var now = DateTime.UtcNow;
        db.QuizSessions.Add(new QuizSession { Id = session, UserId = user, StartedAt = now });
        db.SyncEventLogs.Add(new SyncEventLog { OperationId = operation, DeviceId = device, UserId = user,
            ClientSequence = 1, OperationType = "submit_answer", PayloadHash = IdempotencyPayloadCanonicalizer.ComputePayloadHash("{}"),
            PayloadJson = "{}", Status = SyncEventStatuses.Processed, OccurredAtUtc = now, ReceivedAtUtc = now, ProcessedAtUtc = now });
        db.UserAnswers.Add(new UserAnswer { SyncOperationId = operation, DeviceId = device, ClientSequence = 1,
            UserId = user, QuestionId = question.Id, QuizSessionId = session, Answer = question.Options.First(x => x.IsCorrect).Text,
            IsCorrect = true, TimeSpentSeconds = 1, AnsweredAt = now });
        await db.SaveChangesAsync();
        return new Evidence(user, device, operation);
    }
}
