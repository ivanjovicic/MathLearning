using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using MathLearning.Core.Services;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.Leaderboard;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace MathLearning.Tests.Endpoints;

// Other pupils see only the nickname (UserProfile.Username), never DisplayName, and a user id is
// never shown as a name. Leaderboards, friends, search and public profiles read the opt-in flag
// from the database at request time, so opting out takes effect on the next request.
// The real database-backed leaderboard service is used here, not the Redis mock.
public sealed class PupilNamePrivacyIntegrationTests
{
    [Fact]
    public async Task OtherPupils_SeeNicknameOnly_NeverDisplayName()
    {
        using var factory = CreateFactory();
        var token = Guid.NewGuid().ToString("N");
        var viewer = $"viewer-{token}";
        var target = $"target-{token}";
        var nickname = $"nick-{token}";
        var realName = $"Real Name {token}";
        await SeedPupilAsync(factory, viewer, $"viewer-{token}", "Viewer Real", xp: 10);
        await SeedPupilAsync(factory, target, nickname, realName, xp: 900);
        await FollowAsync(factory, viewer, target);
        var client = factory.CreateClient();

        using var global = await SendAsync(client, viewer, "/api/leaderboard/global?range=allTime&limit=200");
        var globalItems = await ReadJsonAsync(global);
        Assert.Equal(nickname, FindName(globalItems.EnumerateArray(), "userId", "displayName", target));
        Assert.DoesNotContain(realName, globalItems.GetRawText());

        using var friends = await SendAsync(client, viewer, "/api/leaderboard/friends?period=weekly&limit=50");
        var friendItems = (await ReadJsonAsync(friends)).GetProperty("items");
        Assert.Equal(nickname, FindName(friendItems.EnumerateArray(), "userId", "displayName", target));
        Assert.DoesNotContain(realName, friendItems.GetRawText());

        using var search = await SendAsync(client, viewer, $"/api/users/search?query={Uri.EscapeDataString(nickname)}");
        var searchResults = await ReadJsonAsync(search);
        Assert.Equal(nickname, FindName(searchResults.EnumerateArray(), "userId", "displayName", target));

        using var searchByRealName = await SendAsync(client, viewer, $"/api/users/search?query={Uri.EscapeDataString(realName)}");
        Assert.Empty((await ReadJsonAsync(searchByRealName)).EnumerateArray().ToList());

        using var publicProfile = await SendAsync(client, viewer, $"/api/users/{target}/profile");
        Assert.Equal(HttpStatusCode.OK, publicProfile.StatusCode);
        Assert.Equal(nickname, (await ReadJsonAsync(publicProfile)).GetProperty("displayName").GetString());
    }

    [Fact]
    public async Task OwnProfile_StillShowsDisplayName_AndDefaultsToOptedIn()
    {
        using var factory = CreateFactory();
        var token = Guid.NewGuid().ToString("N");
        var target = $"own-{token}";
        var realName = $"Real Name {token}";
        await SeedPupilAsync(factory, target, $"nick-{token}", realName, xp: 5);
        var client = factory.CreateClient();

        using var own = await SendAsync(client, target, "/api/users/profile");
        Assert.Equal(HttpStatusCode.OK, own.StatusCode);
        var payload = await ReadJsonAsync(own);
        Assert.Equal(realName, payload.GetProperty("displayName").GetString());
        Assert.True(payload.GetProperty("leaderboardOptIn").GetBoolean());
    }

    [Fact]
    public async Task OptOut_RemovesFromEveryList_AndSearch_UntilOptedBackIn()
    {
        using var factory = CreateFactory();
        var token = Guid.NewGuid().ToString("N");
        var viewer = $"viewer-optout-{token}";
        var target = $"target-optout-{token}";
        var nickname = $"nick-optout-{token}";
        await SeedPupilAsync(factory, viewer, $"viewer-optout-{token}", "Viewer", xp: 10);
        await SeedPupilAsync(factory, target, nickname, $"Real Optout {token}", xp: 900);
        await FollowAsync(factory, viewer, target);
        var client = factory.CreateClient();

        using var optOut = await SendAsync(client, target, "/api/users/profile", HttpMethod.Put, new { leaderboardOptIn = false });
        Assert.Equal(HttpStatusCode.OK, optOut.StatusCode);
        Assert.False((await ReadJsonAsync(optOut)).GetProperty("leaderboardOptIn").GetBoolean());

        using var global = await SendAsync(client, viewer, "/api/leaderboard/global?range=allTime&limit=200");
        Assert.DoesNotContain(target, (await ReadJsonAsync(global)).GetRawText());

        using var friends = await SendAsync(client, viewer, "/api/leaderboard/friends?period=weekly&limit=50");
        Assert.DoesNotContain(target, (await ReadJsonAsync(friends)).GetProperty("items").GetRawText());

        using var search = await SendAsync(client, viewer, $"/api/users/search?query={Uri.EscapeDataString(nickname)}");
        Assert.Empty((await ReadJsonAsync(search)).EnumerateArray().ToList());

        using var publicProfile = await SendAsync(client, viewer, $"/api/users/{target}/profile");
        Assert.Equal(HttpStatusCode.OK, publicProfile.StatusCode);

        using var optIn = await SendAsync(client, target, "/api/users/profile", HttpMethod.Put, new { leaderboardOptIn = true });
        Assert.Equal(HttpStatusCode.OK, optIn.StatusCode);

        using var globalAgain = await SendAsync(client, viewer, "/api/leaderboard/global?range=allTime&limit=200");
        Assert.Contains(target, (await ReadJsonAsync(globalAgain)).GetRawText());
    }

    [Fact]
    public async Task UserIdStoredAsUsername_ShowsLearnerFallback_NotTheId()
    {
        using var factory = CreateFactory();
        var token = Guid.NewGuid().ToString("N");
        var viewer = $"viewer-fallback-{token}";
        var target = $"sync-{token}";
        await SeedPupilAsync(factory, viewer, $"viewer-fallback-{token}", "Viewer", xp: 10);
        await SeedPupilAsync(factory, target, target, target, xp: 900);
        var client = factory.CreateClient();

        using var publicProfile = await SendAsync(client, viewer, $"/api/users/{target}/profile");
        Assert.Equal("Učenik", (await ReadJsonAsync(publicProfile)).GetProperty("displayName").GetString());

        using var global = await SendAsync(client, viewer, "/api/leaderboard/global?range=allTime&limit=200");
        Assert.Equal("Učenik", FindName((await ReadJsonAsync(global)).EnumerateArray(), "userId", "displayName", target));
    }

    private static WebApplicationFactory<Program> CreateFactory() =>
        new CustomWebApplicationFactory<Program>().WithWebHostBuilder(builder =>
            builder.ConfigureTestServices(services =>
            {
                services.RemoveAll<IRedisLeaderboardService>();
                services.AddScoped<IRedisLeaderboardService, DbBackedRedisLeaderboardService>();
            }));

    private static async Task SeedPupilAsync(
        WebApplicationFactory<Program> factory,
        string userId,
        string username,
        string displayName,
        int xp)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        if (await userManager.FindByIdAsync(userId) is null)
        {
            await userManager.CreateAsync(new IdentityUser { Id = userId, UserName = $"{userId}-login" });
        }

        db.UserProfiles.Add(new UserProfile
        {
            UserId = userId,
            Username = username,
            DisplayName = displayName,
            Level = 1,
            Xp = xp,
            DailyXp = xp,
            WeeklyXp = xp,
            MonthlyXp = xp,
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        });
        await db.SaveChangesAsync();
    }

    private static async Task FollowAsync(WebApplicationFactory<Program> factory, string userId, string friendId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        db.UserFriends.Add(new UserFriend { UserId = userId, FriendId = friendId });
        await db.SaveChangesAsync();
    }

    private async Task<HttpResponseMessage> SendAsync(
        HttpClient client,
        string userId,
        string path,
        HttpMethod? method = null,
        object? body = null)
    {
        using var request = new HttpRequestMessage(method ?? HttpMethod.Get, path)
        {
            Content = body is null ? null : JsonContent.Create(body)
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await client.SendAsync(request);
    }

    private static async Task<JsonElement> ReadJsonAsync(HttpResponseMessage response)
    {
        Assert.True(response.IsSuccessStatusCode, $"Expected success but got {response.StatusCode}");
        var json = await response.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<JsonElement>(json);
    }

    private static string? FindName(
        IEnumerable<JsonElement> items,
        string idProperty,
        string nameProperty,
        string userId)
    {
        foreach (var item in items)
        {
            if (item.GetProperty(idProperty).GetString() == userId)
            {
                return item.GetProperty(nameProperty).GetString();
            }
        }

        Assert.Fail($"User {userId} was not in the list.");
        return null;
    }
}
