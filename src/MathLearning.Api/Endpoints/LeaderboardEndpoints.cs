using MathLearning.Application.DTOs.Leaderboard;
using MathLearning.Application.Helpers;
using MathLearning.Application.DTOs.Progress;
using MathLearning.Application.Services;
using MathLearning.Application.DTOs.Cosmetics;
using MathLearning.Core.DTOs;
using MathLearning.Core.Services;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services;
using MathLearning.Infrastructure.Services.Leaderboard;
using MathLearning.Infrastructure.Services.Performance;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace MathLearning.Api.Endpoints;

public static class LeaderboardEndpoints
{
    private const int MaxLeaderboardLimit = 200;
    private const int MaxSchoolLeaderboardNeighbors = 10;
    private const int MaxSchoolLeaderboardHistoryTake = 120;

    public sealed record AddXpRequest(int Amount);

    public static void MapLeaderboardEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/leaderboard")
            .RequireAuthorization()
            .WithTags("Leaderboard");

        group.MapGet("", async (
            [FromServices] IRedisLeaderboardService leaderboardService,
            [FromServices] ApiDbContext db,
            [FromServices] IAvatarAppearanceReader appearanceReader,
            HttpContext ctx,
            string scope = "global",
            string period = "all_time",
            int limit = 50,
            string? cursor = null,
            bool includeMe = true) =>
        {
            var userId = ctx.User.FindFirst("userId")!.Value;
            scope = NormalizeLeaderboardScope(scope, "global");
            period = NormalizeLeaderboardPeriod(period, "all_time");
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            var leaderboard = await leaderboardService.GetLeaderboardAsync(new LeaderboardRequestDto
            {
                Scope = scope,
                Period = period,
                Limit = limit,
                Cursor = cursor,
                UserId = userId
            });

            var userRankCore = includeMe
                ? await leaderboardService.GetUserRankAsync(new LeaderboardRequestDto { Scope = scope, Period = period, UserId = userId })
                : null;
            var leaderboardUserIds = leaderboard.Select(x => x.UserId).Distinct().ToList();
            var leaderboardProfiles = await LoadPupilsAsync(db, leaderboardUserIds, ctx.RequestAborted);
            var appearanceMap = await appearanceReader.GetAppearancesAsync(leaderboardUserIds, ctx.RequestAborted);

            var items = leaderboard
                .Where(e => !leaderboardProfiles.TryGetValue(e.UserId, out var pupil) || pupil.LeaderboardOptIn)
                .Select(e =>
                {
                    leaderboardProfiles.TryGetValue(e.UserId, out var up);
                    return new LeaderboardItemDto
                    {
                        Rank = e.Rank,
                        UserId = e.UserId,
                        DisplayName = up?.Name ?? PublicPupilName.From(e.UserId, null),
                        AvatarUrl = null,
                        Appearance = appearanceMap.TryGetValue(e.UserId, out var appearance) ? appearance : null,
                        Score = e.Xp,
                        StreakDays = up?.Streak ?? e.Streak,
                        Level = up?.Level ?? e.Level
                    };
                }).ToList();

            LeaderboardMeDto? me = null;
            if (userRankCore != null)
            {
                me = new LeaderboardMeDto
                {
                    Rank = userRankCore.Rank,
                    Score = userRankCore.Xp,
                    Percentile = 0,
                    Badges = new List<string>()
                };
            }

            return Results.Ok(new LeaderboardResponseDto
            {
                Scope = scope,
                Period = period,
                Items = items,
                Me = me,
                NextCursor = cursor
            });
        })
        .WithName("GetLeaderboard")
        .WithSummary("Get leaderboard with Redis-based queries and real-time updates");

        group.MapGet("/schools", async (
            [FromServices] ILeaderboardService leaderboardService,
            HttpContext ctx,
            string period = "week",
            int limit = 50,
            string? cursor = null) =>
        {
            var userId = ctx.User.FindFirst("userId")!.Value;
            period = NormalizeLeaderboardPeriod(period, "week");
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            var result = await leaderboardService.GetSchoolLeaderboardAsync(userId, period, limit, cursor);
            return Results.Ok(result);
        })
        .WithName("GetSchoolLeaderboard")
        .WithSummary("Get school vs school aggregate leaderboard");

        group.MapGet("/schools/{schoolId:int}", async (
            [FromServices] ISchoolLeaderboardService schoolLeaderboardService,
            int schoolId,
            string period = "week",
            int neighbors = 2,
            CancellationToken ct = default) =>
        {
            period = NormalizeLeaderboardPeriod(period, "week");
            neighbors = Math.Clamp(neighbors, 1, MaxSchoolLeaderboardNeighbors);
            var result = await schoolLeaderboardService.GetSchoolLeaderboardDetailsAsync(schoolId, period, neighbors, ct);
            return result is null ? Results.NotFound() : Results.Ok(result);
        })
        .WithName("GetSchoolLeaderboardDetail")
        .WithSummary("Get school leaderboard details and nearby ranks");

        group.MapGet("/schools/history/{schoolId:int}", async (
            [FromServices] ISchoolLeaderboardService schoolLeaderboardService,
            int schoolId,
            string period = "week",
            int take = 30,
            string? from = null,
            string? to = null,
            CancellationToken ct = default) =>
        {
            // Mobile compatibility: older clients may send from/to query params.
            // Canonical parameters are period and take.
            _ = from;
            _ = to;
            period = NormalizeLeaderboardPeriod(period, "week");
            take = Math.Clamp(take, 1, MaxSchoolLeaderboardHistoryTake);
            var result = await schoolLeaderboardService.GetSchoolLeaderboardHistoryAsync(schoolId, period, take, ct);
            return Results.Ok(result);
        })
        .WithName("GetSchoolLeaderboardHistory")
        .WithSummary("Get historical school rank snapshots. Supported params: period, take.");

        group.MapGet("/global", async (
            [FromServices] ApiDbContext db,
            [FromServices] IAvatarAppearanceReader appearanceReader,
            [FromServices] ILogger<Program> logger,
            HttpContext ctx,
            string range = "allTime",
            int limit = 50) =>
        {
            var startedAt = DateTime.UtcNow;
            range = NormalizeGlobalLeaderboardRange(range);
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            var rankedRows = await ToListAsync(
                CompiledQueries.GetGlobalLeaderboard(db, range, limit),
                ctx.RequestAborted);
            var appearanceMap = await appearanceReader.GetAppearancesAsync(
                rankedRows.Select(x => x.UserId).ToList(),
                ctx.RequestAborted);

            var ranked = rankedRows
                .Select((x, index) => new
                {
                    rank = index + 1,
                    userId = x.UserId,
                    displayName = PublicPupilName.From(x.UserId, x.Username),
                    level = x.Level,
                    xp = x.Xp,
                    weeklyXp = x.WeeklyXp,
                    streak = x.Streak,
                    appearance = appearanceMap.TryGetValue(x.UserId, out var appearance) ? appearance : null
                })
                .ToList();

            logger.LogInformation(
                "Global leaderboard query executed. Range={Range} Limit={Limit} Rows={RowCount} ElapsedMs={ElapsedMs}",
                range,
                limit,
                ranked.Count,
                Math.Round((DateTime.UtcNow - startedAt).TotalMilliseconds, 2));

            return Results.Ok(ranked);
        })
        .WithName("GetGlobalLeaderboard")
        .WithSummary("Get global leaderboard (legacy endpoint)");

        group.MapGet("/friends", async (
            [FromServices] IRedisLeaderboardService leaderboardService,
            [FromServices] ApiDbContext db,
            [FromServices] IAvatarAppearanceReader appearanceReader,
            HttpContext ctx,
            string scope = "friends",
            string period = "weekly",
            int limit = 50) =>
        {
            scope = NormalizeLeaderboardScope(scope, "friends");
            period = NormalizeLeaderboardPeriod(period, "weekly");
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            return await GetFriendsLeaderboardResultAsync(leaderboardService, appearanceReader, db, ctx, scope, period, limit);
        })
        .WithName("GetFriendsLeaderboard")
        .WithSummary("Get friends leaderboard using Redis");

        // Mobile compatibility alias. Canonical route remains: GET /api/leaderboard/friends
        group.MapGet("/rivals", async (
            [FromServices] IRedisLeaderboardService leaderboardService,
            [FromServices] ApiDbContext db,
            [FromServices] IAvatarAppearanceReader appearanceReader,
            HttpContext ctx,
            string scope = "friends",
            string period = "weekly",
            int limit = 50) =>
        {
            scope = NormalizeLeaderboardScope(scope, "friends");
            period = NormalizeLeaderboardPeriod(period, "weekly");
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            return await GetFriendsLeaderboardResultAsync(leaderboardService, appearanceReader, db, ctx, scope, period, limit);
        })
        .WithName("GetRivalsLeaderboardCompatibilityAlias")
        .WithSummary("Mobile compatibility alias for GET /api/leaderboard/friends");

        group.MapGet("/student", async (
            [FromServices] IStudentLeaderboardService studentLeaderboardService,
            HttpContext ctx,
            string scope = "global",
            string period = "all_time",
            int limit = 50,
            string? cursor = null,
            bool includeMe = true,
            CancellationToken ct = default) =>
        {
            var userId = ctx.User.FindFirst("userId")!.Value;
            scope = NormalizeLeaderboardScope(scope, "global");
            period = NormalizeLeaderboardPeriod(period, "all_time");
            limit = Math.Clamp(limit, 1, MaxLeaderboardLimit);
            try
            {
                var result = await studentLeaderboardService.GetLeaderboardAsync(userId, scope, period, limit, cursor, includeMe, ct);
                return Results.Ok(result);
            }
            catch (LeaderboardCursorException ex)
            {
                return Results.BadRequest(new
                {
                    success = false,
                    errorCode = ex.ErrorCode,
                    message = ex.Message
                });
            }
        })
        .WithName("GetStudentLeaderboard")
        .WithSummary("Get student leaderboard (DB-backed, full cosmetics and badge processing)")
        .WithDescription("Uses a versioned student cursor bound to normalized scope and period. Invalid, mismatched, or unsupported student cursors return 400.");

        group.MapPost("/admin/add-xp/{userId}", async (
            [FromServices] IXpTrackingService xpService,
            string userId,
            [FromBody] AddXpRequest req) =>
        {
            if (req.Amount == 0)
            {
                return Results.BadRequest(new { error = "Nedostaje amount" });
            }

            var profile = await xpService.AddXpAsync(userId, req.Amount);
            return Results.Ok(new { message = $"XP promenjen za korisnika {userId}", newXp = profile.Xp, newLevel = profile.Level });
        })
        .RequireAuthorization("Admin")
        .WithName("AdminAddXp")
        .WithSummary("Ručno dodeljuje XP korisniku (bonus/korekcija, admin endpoint)");

        group.MapPost("/admin/reset-xp/{userId}", async (
            [FromServices] IXpTrackingService xpService,
            string userId) =>
        {
            await xpService.ResetTimeBasedXpAsync(userId);
            return Results.Ok(new { message = $"XP reset for user {userId}" });
        })
        .RequireAuthorization("Admin")
        .WithName("AdminResetXp")
        .WithSummary("Resetuje XP (daily/weekly/monthly) za korisnika (admin endpoint)");
    }

    private static async Task<List<T>> ToListAsync<T>(IAsyncEnumerable<T> source, CancellationToken cancellationToken)
    {
        var results = new List<T>();
        await foreach (var item in source.WithCancellation(cancellationToken))
        {
            results.Add(item);
        }

        return results;
    }

    private static string NormalizeLeaderboardScope(string? scope, string fallback)
    {
        var trimmed = scope?.Trim();
        if (string.IsNullOrWhiteSpace(trimmed))
        {
            return fallback;
        }

        return IsAllowedValue(trimmed, "global", "school", "faculty", "friends")
            ? trimmed
            : fallback;
    }

    private static string NormalizeLeaderboardPeriod(string? period, string fallback)
    {
        var trimmed = period?.Trim();
        if (string.IsNullOrWhiteSpace(trimmed))
        {
            return fallback;
        }

        return IsAllowedValue(trimmed, "day", "daily", "week", "weekly", "month", "monthly", "all", "alltime", "all_time")
            ? trimmed
            : fallback;
    }

    private static string NormalizeGlobalLeaderboardRange(string? range)
    {
        var trimmed = range?.Trim();
        if (string.IsNullOrWhiteSpace(trimmed))
        {
            return "allTime";
        }

        return trimmed.ToLowerInvariant() switch
        {
            "weekly" or "week" or "day" or "daily" => "weekly",
            "alltime" or "all_time" or "all" or "all-time" => "allTime",
            _ => "allTime"
        };
    }

    private sealed record PupilSummary(string Name, int Level, int Streak, bool LeaderboardOptIn);

    // Other pupils see the nickname only. Callers drop opted-out pupils, so a cached leaderboard
    // (Redis) cannot keep listing them after an opt-out. A user without a profile keeps the fallback name.
    private static async Task<Dictionary<string, PupilSummary>> LoadPupilsAsync(
        ApiDbContext db,
        List<string> userIds,
        CancellationToken ct)
    {
        var rows = await db.UserProfiles.AsNoTracking()
            .Where(p => userIds.Contains(p.UserId))
            .Select(p => new { p.UserId, p.Username, p.Level, p.Streak, p.LeaderboardOptIn })
            .ToListAsync(ct);

        return rows.ToDictionary(
            p => p.UserId,
            p => new PupilSummary(PublicPupilName.From(p.UserId, p.Username), p.Level, p.Streak, p.LeaderboardOptIn));
    }

    private static bool IsAllowedValue(string value, params string[] allowedValues) =>
        allowedValues.Any(candidate => string.Equals(candidate, value, StringComparison.OrdinalIgnoreCase));

    private static async Task<IResult> GetFriendsLeaderboardResultAsync(
        IRedisLeaderboardService leaderboardService,
        IAvatarAppearanceReader appearanceReader,
        ApiDbContext db,
        HttpContext ctx,
        string scope,
        string period,
        int limit)
    {
        var userId = ctx.User.FindFirst("userId")!.Value;
        var leaderboard = await leaderboardService.GetLeaderboardAsync(new LeaderboardRequestDto
        {
            Scope = scope,
            Period = period,
            Limit = limit,
            UserId = userId
        });
        var userRankCore = await leaderboardService.GetUserRankAsync(new LeaderboardRequestDto
        {
            Scope = scope,
            Period = period,
            UserId = userId
        });
        var friendsUserIds = leaderboard.Select(x => x.UserId).Distinct().ToList();
        var friendsProfiles = await LoadPupilsAsync(db, friendsUserIds, ctx.RequestAborted);
        var appearanceMap = await appearanceReader.GetAppearancesAsync(friendsUserIds, ctx.RequestAborted);

        var items = leaderboard
            .Where(e => !friendsProfiles.TryGetValue(e.UserId, out var pupil) || pupil.LeaderboardOptIn)
            .Select(e =>
            {
                friendsProfiles.TryGetValue(e.UserId, out var up);
                return new LeaderboardItemDto
                {
                    Rank = e.Rank,
                    UserId = e.UserId,
                    DisplayName = up?.Name ?? PublicPupilName.From(e.UserId, null),
                    AvatarUrl = null,
                    Appearance = appearanceMap.TryGetValue(e.UserId, out var appearance) ? appearance : null,
                    Score = e.Xp,
                    StreakDays = up?.Streak ?? e.Streak,
                    Level = up?.Level ?? e.Level
                };
            }).ToList();

        LeaderboardMeDto? me = null;
        if (userRankCore != null)
        {
            me = new LeaderboardMeDto
            {
                Rank = userRankCore.Rank,
                Score = userRankCore.Xp,
                Percentile = 0,
                Badges = new List<string>()
            };
        }

        return Results.Ok(new LeaderboardResponseDto
        {
            Scope = scope,
            Period = period,
            Items = items,
            Me = me,
            NextCursor = null
        });
    }
}
