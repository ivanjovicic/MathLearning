using MathLearning.Application.DTOs.Sync;
using MathLearning.Application.DTOs.Common;
using MathLearning.Application.Services;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.Sync;
using MathLearning.Api.Middleware;
using Microsoft.EntityFrameworkCore;

namespace MathLearning.Api.Endpoints;

public static class SyncEndpoints
{
    public static void MapSyncEndpoints(this IEndpointRouteBuilder app)
    {
        var syncGroup = app.MapGroup("/api")
            .RequireAuthorization()
            .WithTags("Sync");

        syncGroup.MapPost("/devices/register", async (
            RegisterSyncDeviceRequest request,
            ISyncService syncService,
            HttpContext ctx,
            CancellationToken cancellationToken) =>
        {
            ctx.Response.Headers.CacheControl = "no-store";
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Results.Unauthorized();
            }

            try
            {
                var response = await syncService.RegisterDeviceAsync(userId, request, cancellationToken);
                return Results.Ok(response);
            }
            catch (SyncRequestValidationException ex)
            {
                return Results.Json(
                    ApiResult<object>.Fail(
                        ex.PublicMessage,
                        ex.ErrorCode,
                        SafeClientErrorResponse.BuildClientDetails(ctx, ctx.TraceIdentifier),
                        ctx.TraceIdentifier),
                    statusCode: ex.StatusCode);
            }
            catch (SyncDeviceLifecycleException ex)
            {
                return DeviceLifecycleFailure(ctx, ex);
            }
        });

        syncGroup.MapPost("/devices/credential/replace", async (
            ReplaceSyncDeviceCredentialRequest request,
            ISyncService syncService,
            HttpContext ctx,
            CancellationToken cancellationToken) =>
        {
            ctx.Response.Headers.CacheControl = "no-store";
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId)) return Results.Unauthorized();
            try
            {
                return Results.Ok(await syncService.ReplaceDeviceCredentialAsync(
                    userId, request.DeviceId ?? string.Empty, request, cancellationToken));
            }
            catch (SyncDeviceLifecycleException ex)
            {
                return DeviceLifecycleFailure(ctx, ex);
            }
        });

        syncGroup.MapPost("/sync", async (
            SyncRequestDto request,
            ISyncService syncService,
            HttpContext ctx,
            CancellationToken cancellationToken) =>
        {
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Results.Unauthorized();
            }

            try
            {
                var response = await syncService.SyncAsync(userId, request, cancellationToken);
                return Results.Ok(response);
            }
            catch (SyncRequestValidationException ex)
            {
                return Results.Json(
                    ApiResult<object>.Fail(
                        ex.PublicMessage,
                        ex.ErrorCode,
                        SafeClientErrorResponse.BuildClientDetails(ctx, ctx.TraceIdentifier),
                        ctx.TraceIdentifier),
                    statusCode: ex.StatusCode);
            }
            catch (SyncConcurrencyException ex)
            {
                return Results.Conflict(new { error = "sync_conflict", message = ex.Message });
            }
            catch (SyncDeviceLifecycleException ex)
            {
                return DeviceLifecycleFailure(ctx, ex);
            }
            catch (InvalidOperationException ex)
            {
                return Results.BadRequest(new { error = ex.Message });
            }
        });

        syncGroup.MapGet("/offline/bundle", async (
            IOfflineBundleService offlineBundleService,
            HttpContext ctx,
            CancellationToken cancellationToken,
            int? subtopicId,
            int questionCount = 100) =>
        {
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Results.Unauthorized();
            }

            var acceptLanguage = ctx.Request.Headers.AcceptLanguage.ToString();
            return Results.Ok(await offlineBundleService.GetBundleAsync(userId, subtopicId, questionCount, acceptLanguage, cancellationToken));
        });

        syncGroup.MapGet("/offline/bundle/manifest", async (
            IOfflineBundleService offlineBundleService,
            HttpContext ctx,
            CancellationToken cancellationToken,
            int? subtopicId,
            int questionCount = 100) =>
        {
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Results.Unauthorized();
            }

            var acceptLanguage = ctx.Request.Headers.AcceptLanguage.ToString();
            var bundle = await offlineBundleService.GetBundleAsync(userId, subtopicId, questionCount, acceptLanguage, cancellationToken);
            return Results.Ok(bundle.Manifest);
        });

        syncGroup.MapGet("/sync/checkpoint", async (
            string deviceId,
            ApiDbContext db,
            HttpContext ctx,
            CancellationToken cancellationToken) =>
        {
            var userId = ctx.User.FindFirst("userId")?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Results.Unauthorized();
            }

            var state = await db.DeviceSyncStates
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.UserId == userId && x.DeviceId == deviceId, cancellationToken);
            if (state is null)
            {
                return Results.NotFound(new { error = "Device sync state not found." });
            }

            var latestServerEvent = await db.ServerSyncEvents
                .AsNoTracking()
                .Where(x => x.UserId == userId)
                .Select(x => (long?)x.Id)
                .MaxAsync(cancellationToken) ?? 0;

            return Results.Ok(new
            {
                deviceId = state.DeviceId,
                lastAcknowledgedEvent = state.LastAcknowledgedEvent,
                lastProcessedClientSequence = state.LastProcessedClientSequence,
                lastSyncTimeUtc = state.LastSyncTimeUtc,
                latestServerEvent
            });
        });

        syncGroup.MapGet("/sync/metrics", (SyncMetricsService metricsService) =>
            Results.Ok(metricsService.Snapshot()))
            .RequireAuthorization(DesignTokenSecurity.AdminPolicy);
    }

    private static IResult DeviceLifecycleFailure(HttpContext context, SyncDeviceLifecycleException ex) =>
        Results.Json(ApiResult<object>.Fail(
            ex.Message, ex.ErrorCode,
            ex.CredentialVersion is null ? null : new { credentialVersion = ex.CredentialVersion },
            context.TraceIdentifier), statusCode: ex.StatusCode);
}
