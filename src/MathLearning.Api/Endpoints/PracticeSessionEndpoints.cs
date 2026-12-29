using MathLearning.Api.Extensions;
using MathLearning.Api.Services;
using MathLearning.Application.DTOs.Common;
using MathLearning.Application.DTOs.Practice;
using MathLearning.Application.Services;
using Microsoft.Extensions.Logging;

namespace MathLearning.Api.Endpoints;

public static class PracticeSessionEndpoints
{
    public static void MapPracticeSessionEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/practice/session")
            .RequireAuthorization()
            .WithTags("Practice Session");

        group.MapPost("/start", async (
            StartPracticeSessionRequest request,
            IPracticeSessionService service,
            HttpContext ctx,
            ILogger<PracticeSessionService> logger) =>
        {
            var userId = ResolveUserId(ctx);
            if (userId is null)
                return ApiResult<object>.Fail("Unauthorized", "UNAUTHORIZED").ToHttpResult(ctx);

            try
            {
                var result = await service.StartSessionAsync(userId, request, ctx.RequestAborted);
                return ApiResult<StartPracticeSessionResponse>.Ok(result).ToHttpResult(ctx);
            }
            catch (Exception ex)
            {
                return MapError<StartPracticeSessionResponse>(ex, logger).ToHttpResult(ctx);
            }
        })
        .WithName("StartPracticeSession");

        group.MapPost("/{sessionId:guid}/answer", async (
            Guid sessionId,
            SubmitPracticeAnswerRequest request,
            IPracticeSessionService service,
            HttpContext ctx,
            ILogger<PracticeSessionService> logger) =>
        {
            var userId = ResolveUserId(ctx);
            if (userId is null)
                return ApiResult<object>.Fail("Unauthorized", "UNAUTHORIZED").ToHttpResult(ctx);

            try
            {
                var result = await service.SubmitAnswerAsync(userId, sessionId, request, ctx.RequestAborted);
                return ApiResult<SubmitPracticeAnswerResponse>.Ok(result).ToHttpResult(ctx);
            }
            catch (Exception ex)
            {
                return MapError<SubmitPracticeAnswerResponse>(ex, logger).ToHttpResult(ctx);
            }
        })
        .WithName("SubmitPracticeSessionAnswer");

        group.MapPost("/{sessionId:guid}/complete", async (
            Guid sessionId,
            IPracticeSessionService service,
            HttpContext ctx,
            ILogger<PracticeSessionService> logger) =>
        {
            var userId = ResolveUserId(ctx);
            if (userId is null)
                return ApiResult<object>.Fail("Unauthorized", "UNAUTHORIZED").ToHttpResult(ctx);

            try
            {
                var result = await service.CompleteSessionAsync(userId, sessionId, ctx.RequestAborted);
                return ApiResult<CompletePracticeSessionResponse>.Ok(result).ToHttpResult(ctx);
            }
            catch (Exception ex)
            {
                return MapError<CompletePracticeSessionResponse>(ex, logger).ToHttpResult(ctx);
            }
        })
        .WithName("CompletePracticeSession");
    }

    private static string? ResolveUserId(HttpContext ctx) =>
        ctx.User.FindFirst("userId")?.Value;

    internal static ApiResult<T> MapError<T>(Exception ex, ILogger logger)
    {
        if (ex is KeyNotFoundException &&
            ex.Message.StartsWith("No playable questions", StringComparison.OrdinalIgnoreCase))
        {
            return ApiResult<T>.Fail(ex.Message, "NO_PLAYABLE_QUESTIONS");
        }

        // Only known domain conflicts are 409. Anything else is an unexpected failure:
        // log the full exception and return a safe 500 message.
        return ex switch
        {
            ArgumentException => ApiResult<T>.Fail(ex.Message, "VALIDATION_ERROR"),
            KeyNotFoundException => ApiResult<T>.Fail(ex.Message, "NOT_FOUND"),
            PracticeSessionConflictException => ApiResult<T>.Fail(ex.Message, "CONFLICT"),
            _ => LogUnexpected<T>(ex, logger)
        };
    }

    private static ApiResult<T> LogUnexpected<T>(Exception ex, ILogger logger)
    {
        logger.LogError(ex, "Practice session request failed with an unexpected exception.");
        return ApiResult<T>.Fail("Practice session request failed.", "INTERNAL_ERROR");
    }
}
