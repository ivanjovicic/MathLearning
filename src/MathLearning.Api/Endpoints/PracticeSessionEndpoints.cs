using MathLearning.Api.Extensions;
using MathLearning.Api.Services;
using MathLearning.Application.DTOs.Common;
using MathLearning.Application.DTOs.Practice;
using MathLearning.Application.Services;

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
            HttpContext ctx) =>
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
                return MapError<StartPracticeSessionResponse>(ex, LoggerFor(ctx)).ToHttpResult(ctx);
            }
        })
        .WithName("StartPracticeSession");

        group.MapPost("/{sessionId:guid}/answer", async (
            Guid sessionId,
            SubmitPracticeAnswerRequest request,
            IPracticeSessionService service,
            HttpContext ctx) =>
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
                return MapError<SubmitPracticeAnswerResponse>(ex, LoggerFor(ctx)).ToHttpResult(ctx);
            }
        })
        .WithName("SubmitPracticeSessionAnswer");

        group.MapPost("/{sessionId:guid}/complete", async (
            Guid sessionId,
            IPracticeSessionService service,
            HttpContext ctx) =>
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
                return MapError<CompletePracticeSessionResponse>(ex, LoggerFor(ctx)).ToHttpResult(ctx);
            }
        })
        .WithName("CompletePracticeSession");
    }

    private static string? ResolveUserId(HttpContext ctx) =>
        ctx.User.FindFirst("userId")?.Value;

    private static ILogger LoggerFor(HttpContext ctx) =>
        ctx.RequestServices.GetRequiredService<ILoggerFactory>()
            .CreateLogger(typeof(PracticeSessionEndpoints).FullName!);

    internal static ApiResult<T> MapError<T>(Exception ex, ILogger logger)
    {
        if (ex is KeyNotFoundException &&
            ex.Message.StartsWith("No playable questions", StringComparison.OrdinalIgnoreCase))
        {
            return ApiResult<T>.Fail(ex.Message, "NO_PLAYABLE_QUESTIONS");
        }

        return ex switch
        {
            ArgumentException => ApiResult<T>.Fail(ex.Message, "VALIDATION_ERROR"),
            KeyNotFoundException => ApiResult<T>.Fail(ex.Message, "NOT_FOUND"),
            // Only known practice-session state conflicts are 409. Any other failure, including an
            // InvalidOperationException from the persistence layer, is an unexpected server error.
            PracticeSessionConflictException => ApiResult<T>.Fail(ex.Message, "CONFLICT"),
            _ => LogUnexpected<T>(ex, logger)
        };
    }

    private static ApiResult<T> LogUnexpected<T>(Exception ex, ILogger logger)
    {
        logger.LogError(ex, "Practice session request failed unexpectedly.");
        return ApiResult<T>.Fail("Practice session request failed.", "INTERNAL_ERROR");
    }
}
