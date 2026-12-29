using MathLearning.Application.DTOs.Quiz;
using MathLearning.Application.DTOs.Progress;
using MathLearning.Application.Helpers;
using MathLearning.Application.Services;
using MathLearning.Api.Services;
using MathLearning.Domain.Entities;
using MathLearning.Domain.Events;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Infrastructure.Services.Idempotency;
using MathLearning.Infrastructure.Services;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Npgsql;
using System.Data;
using System.Text.Json;

namespace MathLearning.Api.Endpoints;

public static class QuizEndpoints
{
    private const int DefaultQuizQuestionCount = 10;
    private const int MinQuizQuestionCount = 1;
    private const int MaxQuizQuestionCount = 25;
    private static readonly TimeSpan QuizSessionLifetime = TimeSpan.FromHours(24);

    public static void MapQuizEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/quiz")
                       .RequireAuthorization()
                       .WithTags("Quiz");

        // ?? START QUIZ
        group.MapPost("/start", async (
            StartQuizRequest request,
            ApiDbContext db,
            HttpContext ctx,
            IssuedMathVisualService visualService) =>
        {
            string userId = ctx.User.FindFirst("userId")!.Value;
            string lang = await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);
            var questionCount = NormalizeQuizQuestionCount(request.QuestionCount);

            var scope = await QuizContentScopeResolver.ResolveAsync(db, request.SubtopicId, ctx.RequestAborted);
            if (scope is null)
            {
                return Results.NotFound(new
                {
                    errorCode = "UNKNOWN_CONTENT_ID",
                    message = "No topic or subtopic matches the requested content id."
                });
            }

            var scopedQuery = QuizContentScopeResolver.ApplyScope(
                db.Questions.AsNoTracking().WherePlayable(),
                scope);

            var questionIds = await SelectRandomQuestionIdsAsync(
                scopedQuery,
                questionCount,
                ctx.RequestAborted);

            if (questionIds.Count == 0)
                return Results.NotFound(new { errorCode = "NO_PLAYABLE_QUESTIONS", message = "No playable questions are published for this topic." });

            var quiz = new QuizSession
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                StartedAt = DateTime.UtcNow
            };

            db.QuizSessions.Add(quiz);
            var questions = await LoadQuestionsWithDetailsByIds(db, questionIds, ctx.RequestAborted);
            quiz.SetIssuedQuestions(questions, await visualService.BuildAsync(
                questions, lang, quiz.Id, userId, ctx.RequestAborted));

            var questionDtos = questions.Select(q => MapQuestionDto(
                q, visualService.ResolveLocale(q, lang), visualService.IsDesignatedPackSubtopic(q))).ToList();

            await db.SaveChangesAsync();

            return Results.Ok(new QuizResponse(quiz.Id, questionDtos));
        });

        // ?? LEGACY MOBILE QUESTIONS ENDPOINT
        group.MapGet("/questions", async (
            ApiDbContext db,
            HttpContext ctx,
            IssuedMathVisualService visualService,
            string? topic,
            int? subtopicId,
            int count = DefaultQuizQuestionCount) =>
        {
            if (subtopicId is not > 0 && !string.IsNullOrWhiteSpace(topic) &&
                !ParseTopicIdFromTopic(topic).HasValue)
                return Results.BadRequest(new { errorCode = "INVALID_TOPIC_KEY", message = "A numeric topic key is required." });

            if (subtopicId is not > 0 && string.IsNullOrWhiteSpace(topic))
                return Results.BadRequest(new { errorCode = "MISSING_CONTENT_ID", message = "A subtopicId or topic key is required." });

            var topicId = ParseTopicIdFromTopic(topic ?? string.Empty);
            return await BuildLegacyQuestionsResponse(
                db,
                ctx,
                count,
                subtopicId is > 0 ? subtopicId : null,
                topicId,
                visualService);
        });

        group.MapPost("/questions", async (
            JsonElement payload,
            ApiDbContext db,
            HttpContext ctx,
            IssuedMathVisualService visualService) =>
        {
            int count = DefaultQuizQuestionCount;
            if (TryGetInt(payload, "count", out var countValue))
                count = countValue;

            int? subtopicId = null;
            int? topicId = null;
            if (TryGetInt(payload, "subtopicId", out var parsedSubtopic) && parsedSubtopic > 0)
            {
                subtopicId = parsedSubtopic;
            }
            else if (TryGetString(payload, "topic", out var topicRaw))
            {
                topicId = ParseTopicIdFromTopic(topicRaw!);
                if (!topicId.HasValue)
                    return Results.BadRequest(new { errorCode = "INVALID_TOPIC_KEY", message = "A numeric topic key is required." });
            }

            if (!subtopicId.HasValue && !topicId.HasValue)
                return Results.BadRequest(new { errorCode = "MISSING_CONTENT_ID", message = "A subtopicId or topic key is required." });

            return await BuildLegacyQuestionsResponse(db, ctx, count, subtopicId, topicId, visualService);
        });

        // ?? NEXT QUESTION (adaptive learning)
        group.MapPost("/next-question", async (
            NextQuestionRequest request,
            ApiDbContext db,
            HttpContext ctx,
            IssuedMathVisualService visualService) =>
        {
            string userId = ctx.User.FindFirst("userId")!.Value;
            string lang = await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);

            var question = await (
                from q in db.Questions.AsNoTracking().WherePlayable()
                    .Include(q => q.Options).ThenInclude(o => o.Translations)
                    .Include(q => q.Translations)
                    .Include(q => q.Steps).ThenInclude(s => s.Translations)
                join s in db.UserQuestionStats
                    .Where(x => x.UserId == userId)
                    on q.Id equals s.QuestionId into stats
                from stat in stats.DefaultIfEmpty()
                where q.SubtopicId == request.SubtopicId
                orderby
                    (stat == null ? 1 : 
                     (double)stat.CorrectAttempts / Math.Max(stat.Attempts, 1)) ascending,
                    q.Difficulty ascending,
                    stat.LastAttemptAt ascending
                select q
            ).FirstOrDefaultAsync();

            if (question == null)
                return Results.NotFound(new
                {
                    errorCode = "NO_PLAYABLE_QUESTIONS",
                    message = "No playable questions are published for this topic."
                });

            lang = visualService.ResolveLocale(question, lang);
            var questionText = InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetText(question, lang)) ?? string.Empty;
            var designatedPack = visualService.IsDesignatedPackSubtopic(question);
            var options = question.Options
                .Select(o => new OptionDto(
                    o.Id,
                    InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetOptionText(o, lang)) ?? string.Empty,
                    o.TextFormat,
                    o.RenderMode,
                    designatedPack ? null : TranslationHelper.GetOptionSemanticsAltText(o, lang)))
                .ToList();

            return Results.Ok(new QuizQuestionDto(
                question.Id,
                question.Type,
                questionText,
                options,
                question.Difficulty,
                designatedPack ? null : InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetHintLight(question, lang)),
                designatedPack ? null : InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetHintMedium(question, lang)),
                question.TextFormat,
                question.HintFormat,
                question.TextRenderMode,
                question.HintRenderMode,
                designatedPack ? null : TranslationHelper.GetQuestionSemanticsAltText(question, lang)
            ));
        });

        // ?? SUBMIT ANSWER
        group.MapPost("/answer", async (
            JsonElement request,
            ApiDbContext db,
            HttpContext ctx,
            MathLearning.Api.Services.LegacyStepExplanationAdapter stepAdapter,
            IssuedMathVisualService visualService,
            XpTrackingService xpTrackingService,
            IOptions<XpTrackingOptions> xpTrackingOptions,
            IIdempotencyLedgerService idempotencyService,
            IdempotencyObservabilityService observability,
            ILogger<Program> logger) =>
        {
            string userId = ctx.User.FindFirst("userId")!.Value;

            if (!TryGetInt(request, "questionId", out var questionId) || questionId <= 0)
                return Results.BadRequest("QuestionId is required");
            if (!TryGetAnswer(request, out var answerText) || string.IsNullOrWhiteSpace(answerText))
                return Results.BadRequest("Answer is required");
            if (!TryGetInt(request, "timeSpentSeconds", out var timeSpentSeconds))
                timeSpentSeconds = 0;
            var hintUsed = TryGetBool(request, "hintUsed", out var parsedHintUsed) && parsedHintUsed;
            var clientId = TryGetString(request, "clientId", out var parsedClientId) ? parsedClientId : null;

            Guid quizSessionId;
            string? quizIdRaw = null;
            if (TryGetString(request, "quizId", out var legacyQuizId))
                quizIdRaw = legacyQuizId;
            else if (TryGetString(request, "sessionId", out var sessionId))
                quizIdRaw = sessionId;

            if (!Guid.TryParse(quizIdRaw, out quizSessionId))
            {
                return Results.BadRequest(new
                {
                    errorCode = "QUIZ_SESSION_ID_REQUIRED",
                    message = "A valid quiz session id is required."
                });
            }

            var quizIdForPayload = quizSessionId.ToString();
            var hasIdempotency = QuizEndpointHelpers.TryResolveQuizAnswerKeys(
                request,
                out var operationId,
                out var idempotencyKey);
            if (hasIdempotency)
            {
                var idempotencyPayload = QuizEndpointHelpers.BuildQuizAnswerIdempotencyPayload(
                    quizIdForPayload,
                    questionId,
                    answerText!,
                    timeSpentSeconds);

                IdempotentQuizAnswerResult processingResult;
                try
                {
                    processingResult = await ApiDbTransactionHelpers.ExecuteWithSerializableRetryAsync(
                        db,
                        logger,
                        async () =>
                        {
                            var beginTuple = await QuizEndpointHelpers.TryBeginQuizAnswerAsync(
                                idempotencyService,
                                userId,
                                operationId,
                                idempotencyKey,
                                idempotencyPayload,
                                ctx.RequestAborted);
                            if (beginTuple.Error is not null)
                                throw new IdempotentQuizAnswerEarlyReturnException(beginTuple.Error);

                            var begin = beginTuple.Begin!;
                            if (!begin.ShouldProcess)
                            {
                                if (begin.IsCompleted || begin.IsFailed)
                                {
                                    return IdempotentQuizAnswerResult.FromReplay(begin.ResultJson, begin.Ledger.HttpStatus);
                                }

                                throw new IdempotentQuizAnswerEarlyReturnException(
                                    QuizEndpointHelpers.HandleIdempotentDecision(begin)!);
                            }

                            var issuedSession = await LoadIssuedQuizSessionAsync(
                                db,
                                userId,
                                quizSessionId,
                                questionId,
                                ctx.RequestAborted);
                            if (issuedSession is null)
                            {
                                throw new IdempotentQuizAnswerEarlyReturnException(
                                    QuizSessionNotFoundResult());
                            }

                            var question = await LoadQuestionForAnswerAsync(
                                db,
                                issuedSession,
                                questionId,
                                ctx.RequestAborted);
                            if (question == null)
                            {
                                throw new IdempotentQuizAnswerEarlyReturnException(
                                    Results.NotFound("Question not found"));
                            }

                            var lang = await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);

                            var attemptResult = await ProcessAnswerAttemptWithinTransactionAsync(
                                db,
                                xpTrackingService,
                                userId,
                                new AnswerAttemptInput(
                                    Question: question,
                                    QuestionId: questionId,
                                    AnswerText: answerText!,
                                    TimeSpentSeconds: timeSpentSeconds,
                                    AnsweredAtUtc: DateTime.UtcNow,
                                    IsOffline: false,
                                    Source: "quiz_answer",
                                    ClientId: clientId,
                                    HintUsed: hintUsed,
                                    QuizSessionId: quizSessionId),
                                xpTrackingOptions.Value.EnableAntiCheat,
                                ctx.RequestAborted);

                            var issuedSnapshot = issuedSession.GetIssuedQuestionSnapshot(questionId);
                            var candidateLocale = issuedSnapshot?.MathVisual?.Locale ?? visualService.ResolveLocale(question, lang);
                            var validatedVisual = visualService.ValidateForResponse(
                                issuedSnapshot, candidateLocale, quizSessionId, userId);
                            var responseLocale = validatedVisual?.Locale ?? visualService.ResolveLocale(question, lang);
                            var responseBody = BuildSubmitAnswerResponse(
                                stepAdapter,
                                responseLocale,
                                question,
                                attemptResult,
                                validatedVisual);

                            await idempotencyService.CompleteAsync(
                                begin.LedgerId,
                                responseBody,
                                StatusCodes.Status200OK,
                                ctx.RequestAborted);

                            return new IdempotentQuizAnswerResult(
                                attemptResult,
                                responseBody,
                                ShouldIngest: attemptResult.IngestItem != null);
                        },
                        ctx.RequestAborted,
                        uniqueViolationConstraintName: "UX_UserAnswerAudits_FirstCorrect_PerQuestion");
                }
                catch (IdempotencyLedgerConflictException)
                {
                    return QuizEndpointHelpers.IdempotencyConflictResult(operationId, idempotencyKey);
                }
                catch (IdempotentQuizAnswerEarlyReturnException early)
                {
                    return early.Result;
                }
                catch (Exception)
                {
                    observability.RecordRollback(
                        QuizEndpointHelpers.QuizAnswerEndpoint,
                        QuizOperationTypes.QuizAnswer,
                        operationId,
                        userId);
                    throw;
                }

                if (processingResult.IsReplay)
                    return processingResult.ReplayResult!;

                return Results.Ok(processingResult.ResponseBody!);
            }

            var legacyProcessingResult = await ApiDbTransactionHelpers.ExecuteWithSerializableRetryAsync(
                db,
                logger,
                async () =>
                {
                    var issuedSession = await LoadIssuedQuizSessionAsync(
                        db,
                        userId,
                        quizSessionId,
                        questionId,
                        ctx.RequestAborted);
                    if (issuedSession is null)
                        return null;

                    var question = await LoadQuestionForAnswerAsync(
                        db,
                        issuedSession,
                        questionId,
                        ctx.RequestAborted);
                    if (question is null)
                        return new SingleAnswerTransactionResult(null, null, QuestionMissing: true);

                    var attemptInput = new AnswerAttemptInput(
                        Question: question,
                        QuestionId: questionId,
                        AnswerText: answerText!,
                        TimeSpentSeconds: timeSpentSeconds,
                        AnsweredAtUtc: DateTime.UtcNow,
                        IsOffline: false,
                        Source: "quiz_answer",
                        ClientId: clientId,
                        HintUsed: hintUsed,
                        QuizSessionId: quizSessionId);

                    var result = await ProcessAnswerAttemptWithinTransactionAsync(
                        db,
                        xpTrackingService,
                        userId,
                        attemptInput,
                        xpTrackingOptions.Value.EnableAntiCheat,
                        ctx.RequestAborted);

                    var issuedSnapshot = issuedSession.GetIssuedQuestionSnapshot(questionId);
                    var requestedLocale = await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);
                    var candidateLocale = issuedSnapshot?.MathVisual?.Locale ??
                        visualService.ResolveLocale(question, requestedLocale);
                    var validatedVisual = visualService.ValidateForResponse(
                        issuedSnapshot, candidateLocale, quizSessionId, userId);
                    var responseLocale = validatedVisual?.Locale ?? visualService.ResolveLocale(question, requestedLocale);
                    return new SingleAnswerTransactionResult(
                        result,
                        question,
                        QuestionMissing: false,
                        ResponseLocale: responseLocale,
                        MathVisual: validatedVisual);
                },
                ctx.RequestAborted,
                uniqueViolationConstraintName: "UX_UserAnswerAudits_FirstCorrect_PerQuestion");

            if (legacyProcessingResult is null)
                return QuizSessionNotFoundResult();

            if (legacyProcessingResult.QuestionMissing ||
                legacyProcessingResult.Question is null ||
                legacyProcessingResult.AttemptResult is null)
            {
                return Results.NotFound("Question not found");
            }

            var lang = legacyProcessingResult.ResponseLocale ??
                await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);
            var legacyResponse = BuildSubmitAnswerResponse(
                stepAdapter,
                lang,
                legacyProcessingResult.Question,
                legacyProcessingResult.AttemptResult,
                legacyProcessingResult.MathVisual);

            return Results.Ok(legacyResponse);
        });

        // ?? OFFLINE BATCH SUBMIT (Improved - Idempotent + Server Validation)
        group.MapPost("/offline-submit", async (
            OfflineBatchSubmitRequest request,
            ApiDbContext db,
            HttpContext ctx,
            XpTrackingService xpTrackingService,
            IOptions<XpTrackingOptions> xpTrackingOptions,
            ILogger<Program> logger) =>
        {
            string userId = ctx.User.FindFirst("userId")!.Value;
            return await HandleOfflineBatchSubmitAsync(
                request,
                db,
                ctx,
                xpTrackingService,
                xpTrackingOptions.Value.EnableAntiCheat,
                logger,
                userId);
        });

        // ?? Legacy alias used by mobile app
        group.MapPost("/batch-submit", async (
            JsonElement payload,
            ApiDbContext db,
            HttpContext ctx,
            XpTrackingService xpTrackingService,
            IOptions<XpTrackingOptions> xpTrackingOptions,
            ILogger<Program> logger) =>
        {
            string userId = ctx.User.FindFirst("userId")!.Value;
            var answers = new List<OfflineAnswerDto>();
            var timestampIssues = new List<OfflineBatchSubmitIssue>();
            var utcNow = DateTime.UtcNow;

            if (payload.TryGetProperty("answers", out var answersNode) &&
                answersNode.ValueKind == JsonValueKind.Array)
            {
                foreach (var item in answersNode.EnumerateArray())
                {
                    if (!TryGetInt(item, "questionId", out var questionId) || questionId <= 0)
                        continue;
                    if (!TryGetAnswer(item, out var answerText) || string.IsNullOrWhiteSpace(answerText))
                        continue;

                    if (!TryGetInt(item, "timeSpent", out var timeSpent))
                        TryGetInt(item, "timeSpentSeconds", out timeSpent);
                    TryGetBool(item, "isCorrectOffline", out var isCorrectOffline);

                    TryGetString(item, "answeredAt", out var answeredAtText);
                    if (!OfflineAnswerTimestampPolicy.TryParseLegacy(
                            answeredAtText,
                            utcNow,
                            questionId,
                            out var answeredAt,
                            out var issue))
                    {
                        if (issue is not null)
                            timestampIssues.Add(issue);
                        continue;
                    }

                    if (issue is not null)
                        timestampIssues.Add(issue);

                    answers.Add(new OfflineAnswerDto(
                        questionId,
                        answerText!,
                        isCorrectOffline,
                        timeSpent,
                        answeredAt));
                }
            }

            var sessionToken = ResolveLegacyOfflineBatchSessionToken(payload)
                ?? Guid.NewGuid().ToString();

            return await HandleOfflineBatchSubmitAsync(
                new OfflineBatchSubmitRequest(sessionToken, answers),
                db,
                ctx,
                xpTrackingService,
                xpTrackingOptions.Value.EnableAntiCheat,
                logger,
                userId,
                timestampIssues);
        });

    }

    private static SubmitAnswerResponse BuildSubmitAnswerResponse(
        MathLearning.Api.Services.LegacyStepExplanationAdapter stepAdapter,
        string lang,
        Question questionForFeedback,
        AnswerAttemptResult attemptResult,
        IssuedMathVisualSnapshot? mathVisual)
    {
        string? explanation = null;
        List<StepExplanationDto>? steps = null;
        if (!attemptResult.IsCorrect)
        {
            explanation = InlineLatexFormatter.NormalizeMixedInlineMath(
                TranslationHelper.GetExplanation(questionForFeedback, lang));
            steps = NormalizeStepsForResponse(stepAdapter.GetSteps(questionForFeedback, lang));
        }

        return new SubmitAnswerResponse(
            attemptResult.IsCorrect,
            explanation,
            steps,
            attemptResult.IsFirstTimeCorrect,
            attemptResult.AwardedXp,
            attemptResult.TotalXpAfterAward,
            mathVisual is null ? null : new IssuedMathVisualDto(
                mathVisual.SchemaVersion,
                mathVisual.QuestionId,
                mathVisual.IssuedQuestionVersion,
                mathVisual.ReviewedContentHash,
                mathVisual.TemplateId,
                mathVisual.TemplateVersion,
                mathVisual.Locale,
                mathVisual.Operation,
                mathVisual.TaskShape,
                mathVisual.Rows,
                mathVisual.Columns,
                mathVisual.VisualAidType,
                mathVisual.Groups,
                mathVisual.ExplanationSteps.Select(x => new IssuedMathVisualStepDto(x.Order, x.Text)).ToArray(),
                mathVisual.RevealStage,
                mathVisual.AnswerSettlement),
            ResolveGradedCorrectOptionId(questionForFeedback),
            attemptResult.SessionReward);
    }

    // Mirrors EvaluateAnswerCorrectness: only a multiple-choice question with exactly one correct
    // option has an id to report. The question here already carries the issued snapshot options
    // (ApplyTo), so this is the same option set the grader matched.
    private static int? ResolveGradedCorrectOptionId(Question question)
    {
        if (question.Type != "multiple_choice")
            return null;

        var correctOptions = question.Options.Where(o => o.IsCorrect && o.Id > 0).ToArray();
        return correctOptions.Length == 1 ? correctOptions[0].Id : null;
    }

    private static QuizQuestionDto MapQuestionDto(Question q, string lang, bool suppressPackHintsAndSemantics = false)
    {
        var options = q.Options
            .Select(o => new OptionDto(
                o.Id,
                InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetOptionText(o, lang)) ?? string.Empty,
                o.TextFormat,
                o.RenderMode,
                suppressPackHintsAndSemantics ? null : TranslationHelper.GetOptionSemanticsAltText(o, lang)))
            .ToList();

        return new QuizQuestionDto(
            q.Id,
            q.Type,
            InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetText(q, lang)) ?? string.Empty,
            options,
            q.Difficulty,
            suppressPackHintsAndSemantics ? null : InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetHintLight(q, lang)),
            suppressPackHintsAndSemantics ? null : InlineLatexFormatter.NormalizeMixedInlineMath(TranslationHelper.GetHintMedium(q, lang)),
            q.TextFormat,
            q.HintFormat,
            q.TextRenderMode,
            q.HintRenderMode,
            suppressPackHintsAndSemantics ? null : TranslationHelper.GetQuestionSemanticsAltText(q, lang)
        );
    }

    private static List<StepExplanationDto> NormalizeStepsForResponse(List<StepExplanationDto> steps)
    {
        return steps
            .Select(step => new StepExplanationDto(
                InlineLatexFormatter.NormalizeMixedInlineMath(step.Text) ?? step.Text,
                InlineLatexFormatter.NormalizeMixedInlineMath(step.Hint),
                step.Highlight,
                step.TextFormat,
                step.HintFormat,
                step.TextRenderMode,
                step.HintRenderMode,
                TranslationHelper.ResolveSemanticsAltText(step.SemanticsAltText, step.Text, step.TextFormat)))
            .ToList();
    }

    private static async Task<List<int>> SelectRandomQuestionIdsAsync(
        IQueryable<Question> baseQuery,
        int count,
        CancellationToken ct)
    {
        if (count <= 0)
        {
            return [];
        }

        var total = await baseQuery.CountAsync(ct);
        if (total <= count)
        {
            return await baseQuery
                .OrderBy(q => q.Id)
                .Select(q => q.Id)
                .ToListAsync(ct);
        }

        var orderedIdsQuery = baseQuery
            .OrderBy(q => q.Id)
            .Select(q => q.Id);

        var skip = Random.Shared.Next(0, total);
        var ids = await orderedIdsQuery
            .Skip(skip)
            .Take(count)
            .ToListAsync(ct);

        if (ids.Count < count)
        {
            var remaining = count - ids.Count;
            var wrapAroundIds = await orderedIdsQuery
                .Take(remaining)
                .ToListAsync(ct);

            ids.AddRange(wrapAroundIds);
        }

        return ids;
    }

    private static async Task<IResult> BuildLegacyQuestionsResponse(
        ApiDbContext db,
        HttpContext ctx,
        int count,
        int? subtopicId,
        int? topicId,
        IssuedMathVisualService visualService)
    {
        string userId = ctx.User.FindFirst("userId")!.Value;
        string lang = await ResolveUserLang(db, ctx, userId, ctx.RequestAborted);
        var normalizedCount = NormalizeQuizQuestionCount(count);

        IQueryable<Question> query = db.Questions.AsNoTracking().WherePlayable();

        if (subtopicId is > 0)
        {
            var scope = await QuizContentScopeResolver.ResolveAsync(db, subtopicId.Value, ctx.RequestAborted);
            if (scope is null)
            {
                return Results.NotFound(new
                {
                    errorCode = "UNKNOWN_CONTENT_ID",
                    message = "No topic or subtopic matches the requested content id."
                });
            }

            query = QuizContentScopeResolver.ApplyScope(query, scope);
        }
        else if (topicId.HasValue)
        {
            query = query.Where(q => q.Subtopic != null && q.Subtopic.TopicId == topicId.Value);
        }

        var questionIds = await SelectRandomQuestionIdsAsync(
            query,
            normalizedCount,
            ctx.RequestAborted);
        if (questionIds.Count == 0)
            return Results.NotFound(new { errorCode = "NO_PLAYABLE_QUESTIONS", message = "No playable questions are published for this topic." });
        var questions = await LoadQuestionsWithDetailsByIds(db, questionIds, ctx.RequestAborted);

        var quizSession = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow
        };
        quizSession.SetIssuedQuestions(questions, await visualService.BuildAsync(
            questions, lang, quizSession.Id, userId, ctx.RequestAborted));
        db.QuizSessions.Add(quizSession);
        await db.SaveChangesAsync();

        return Results.Ok(new QuizResponse(
            quizSession.Id,
            questions.Select(q => MapQuestionDto(
                q, visualService.ResolveLocale(q, lang), visualService.IsDesignatedPackSubtopic(q))).ToList()));
    }

    private static async Task<Question?> LoadQuestionForAnswerAsync(
        ApiDbContext db,
        QuizSession issuedSession,
        int questionId,
        CancellationToken ct)
    {
        var question = await db.Questions
            .AsNoTracking()
            .Include(q => q.Options)
            .Include(q => q.Translations)
            .Include(q => q.Steps).ThenInclude(s => s.Translations)
            .FirstOrDefaultAsync(q => q.Id == questionId, ct);

        if (question is null)
        {
            return null;
        }

        var issuedSnapshot = issuedSession.GetIssuedQuestionSnapshot(questionId);
        issuedSnapshot?.ApplyTo(question);
        return question;
    }

    // Load full question graph in a deterministic order by pre-selected IDs.
    // This avoids empty collection navigations when random ordering + Take is used.
    private static async Task<List<Question>> LoadQuestionsWithDetailsByIds(
        ApiDbContext db,
        IReadOnlyList<int> orderedQuestionIds,
        CancellationToken ct)
    {
        if (orderedQuestionIds.Count == 0)
            return new List<Question>();

        var questions = await db.Questions
            .Where(q => orderedQuestionIds.Contains(q.Id))
            .Include(q => q.Options).ThenInclude(o => o.Translations)
            .Include(q => q.Translations)
            .Include(q => q.Steps).ThenInclude(s => s.Translations)
            .AsNoTracking()
            .AsSplitQuery()
            .ToListAsync(ct);

        var orderMap = orderedQuestionIds
            .Select((id, index) => new { id, index })
            .ToDictionary(x => x.id, x => x.index);

        return questions
            .OrderBy(q => orderMap.TryGetValue(q.Id, out var index) ? index : int.MaxValue)
            .ToList();
    }

    private static async Task<IResult> HandleOfflineBatchSubmitAsync(
        OfflineBatchSubmitRequest request,
        ApiDbContext db,
        HttpContext ctx,
        XpTrackingService xpTrackingService,
        bool enableAntiCheat,
        ILogger logger,
        string userId,
        IReadOnlyList<OfflineBatchSubmitIssue>? upstreamIssues = null)
    {
        if (request.Answers == null || request.Answers.Count == 0)
        {
            if (upstreamIssues is { Count: > 0 })
            {
                return Results.Ok(new OfflineBatchSubmitResponse(
                    0,
                    0,
                    1,
                    0,
                    upstreamIssues.ToList()));
            }

            return Results.BadRequest("No answers to import");
        }

        var utcNow = DateTime.UtcNow;
        var (normalizedAnswers, timestampIssues) = NormalizeOfflineAnswers(request.Answers, utcNow);
        if (upstreamIssues is { Count: > 0 })
            timestampIssues.AddRange(upstreamIssues);

        var transactionResult = normalizedAnswers.Count == 0
            ? new OfflineBatchTransactionResult(0)
            : await ProcessOfflineBatchAsync(
                db,
                xpTrackingService,
                logger,
                userId,
                request.SessionId,
                normalizedAnswers,
                enableAntiCheat,
                ctx.RequestAborted);

        if (transactionResult.SessionRejected)
            return QuizSessionNotFoundResult();

        var overview = await CalculateUserOverview(db, userId);

        return Results.Ok(new OfflineBatchSubmitResponse(
            transactionResult.ImportedCount,
            overview.Xp,
            overview.Level,
            overview.Streak,
            timestampIssues.Count > 0 ? timestampIssues : null));
    }

    private static (List<OfflineAnswerDto> Answers, List<OfflineBatchSubmitIssue> Issues) NormalizeOfflineAnswers(
        IReadOnlyList<OfflineAnswerDto> answers,
        DateTime utcNow)
    {
        var normalizedAnswers = new List<OfflineAnswerDto>(answers.Count);
        var issues = new List<OfflineBatchSubmitIssue>();

        foreach (var answer in answers)
        {
            if (!OfflineAnswerTimestampPolicy.TryNormalize(
                    answer.AnsweredAt,
                    utcNow,
                    answer.QuestionId,
                    out var answeredAtUtc,
                    out var issue))
            {
                if (issue is not null)
                    issues.Add(issue);
                continue;
            }

            normalizedAnswers.Add(answer with { AnsweredAt = answeredAtUtc });
        }

        return (normalizedAnswers, issues);
    }

    private static async Task<OfflineBatchTransactionResult> ProcessOfflineBatchAsync(
        ApiDbContext db,
        XpTrackingService xpTrackingService,
        ILogger logger,
        string userId,
        string sessionIdRaw,
        IReadOnlyList<OfflineAnswerDto> answers,
        bool enableAntiCheat,
        CancellationToken cancellationToken)
    {
        return await ApiDbTransactionHelpers.ExecuteWithSerializableRetryAsync(
            db,
            logger,
            async () =>
            {
                var sessionId = ResolveOfflineBatchSessionId(userId, sessionIdRaw);

                var session = await db.QuizSessions
                    .AsNoTracking()
                    .FirstOrDefaultAsync(s => s.Id == sessionId && s.UserId == userId, cancellationToken);
                if (session == null)
                    return new OfflineBatchTransactionResult(0, SessionRejected: true);

                var existingAnswerKeys = await LoadExistingAnswerKeysAsync(db, userId, answers, cancellationToken);
                var seenAnswerKeys = new HashSet<string>(existingAnswerKeys, StringComparer.Ordinal);
                var pendingAnswers = new List<OfflineAnswerDto>(answers.Count);
                var pendingSnapshots = new Dictionary<int, IssuedQuestionContentSnapshot>();
                foreach (var answer in answers)
                {
                    var answerKey = BuildAnswerKey(answer.QuestionId, answer.AnsweredAt);
                    if (!seenAnswerKeys.Add(answerKey))
                        continue;

                    var snapshot = session.GetIssuedQuestionSnapshot(answer.QuestionId);
                    if (!session.HasIssuedQuestion(answer.QuestionId) ||
                        !IsUsableIssuedQuestionSnapshot(snapshot))
                    {
                        return new OfflineBatchTransactionResult(0, SessionRejected: true);
                    }

                    pendingAnswers.Add(answer);
                    pendingSnapshots[answer.QuestionId] = snapshot!;
                }

                if (pendingAnswers.Count == 0)
                    return new OfflineBatchTransactionResult(0);

                var questionIds = pendingAnswers.Select(a => a.QuestionId).Distinct().ToList();
                var questions = await db.Questions
                    .AsNoTracking()
                    .Include(q => q.Options)
                    .Include(q => q.Steps)
                    .Where(q => questionIds.Contains(q.Id))
                    .ToDictionaryAsync(q => q.Id, cancellationToken);

                if (questionIds.Any(questionId => !questions.ContainsKey(questionId)))
                    return new OfflineBatchTransactionResult(0, SessionRejected: true);

                var imported = 0;

                foreach (var answer in pendingAnswers)
                {
                    var question = questions[answer.QuestionId];
                    var snapshot = pendingSnapshots[answer.QuestionId];
                    snapshot.ApplyTo(question);
                    var issuedCorrectOptionId = snapshot.CorrectOptionId;
                    if (string.Equals(snapshot.Type, "multiple_choice", StringComparison.OrdinalIgnoreCase) &&
                        !issuedCorrectOptionId.HasValue)
                    {
                        issuedCorrectOptionId = snapshot.Options.Single(option => option.IsCorrect).Id;
                    }
                    question.SetCorrectOptionId(issuedCorrectOptionId);

                    var result = await ProcessAnswerAttemptWithinTransactionAsync(
                        db,
                        xpTrackingService,
                        userId,
                        new AnswerAttemptInput(
                            question,
                            answer.QuestionId,
                            answer.Answer,
                            answer.TimeSpent,
                            answer.AnsweredAt,
                            true,
                            "offline_submit",
                            null,
                            false,
                            sessionId),
                        enableAntiCheat,
                        cancellationToken);

                    if (!result.WasImported)
                        continue;

                    imported++;
                }

                return new OfflineBatchTransactionResult(imported);
            },
            cancellationToken,
            uniqueViolationConstraintName: "UX_UserAnswerAudits_FirstCorrect_PerQuestion",
            additionalUniqueViolationConstraintNames: ["UX_UserAnswers_NoDuplicate"]);
    }

    private static bool IsUsableIssuedQuestionSnapshot(IssuedQuestionContentSnapshot? snapshot)
    {
        if (snapshot is null || snapshot.QuestionId <= 0 || snapshot.VersionNumber <= 0 ||
            snapshot.Options is null || snapshot.Steps is null)
        {
            return false;
        }

        if (string.Equals(snapshot.Type, "multiple_choice", StringComparison.OrdinalIgnoreCase))
        {
            var correctOptions = snapshot.Options.Where(option => option.IsCorrect).ToArray();
            return correctOptions.Length == 1 && correctOptions[0].Id > 0 &&
                   (!snapshot.CorrectOptionId.HasValue || snapshot.CorrectOptionId == correctOptions[0].Id);
        }

        return string.Equals(snapshot.Type, "open_answer", StringComparison.OrdinalIgnoreCase) &&
               !string.IsNullOrWhiteSpace(snapshot.CorrectAnswer);
    }

    private static Guid ResolveOfflineBatchSessionId(string userId, string sessionIdRaw)
    {
        if (Guid.TryParse(sessionIdRaw, out var parsed))
            return parsed;

        if (string.IsNullOrWhiteSpace(sessionIdRaw))
            return Guid.NewGuid();

        return UserIdGuidMapper.FromIdentityUserId($"{userId}:{sessionIdRaw.Trim()}");
    }

    private static string? ResolveLegacyOfflineBatchSessionToken(JsonElement payload)
    {
        foreach (var field in new[] { "sessionId", "quizId", "batchId", "operationId" })
        {
            if (TryGetString(payload, field, out var value))
                return value;
        }

        return null;
    }

    private static async Task<QuizSession?> LoadIssuedQuizSessionAsync(
        ApiDbContext db,
        string userId,
        Guid quizSessionId,
        int questionId,
        CancellationToken cancellationToken)
    {
        var session = await db.QuizSessions
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.Id == quizSessionId && s.UserId == userId, cancellationToken);

        if (session is null || !session.HasIssuedQuestion(questionId))
        {
            return null;
        }

        var now = DateTime.UtcNow;
        if (session.StartedAt > now || session.StartedAt < now - QuizSessionLifetime)
        {
            return null;
        }

        var issuedQuestionIds = session.GetIssuedQuestionIds();
        if (issuedQuestionIds.Count > 0)
        {
            var answeredQuestionCount = await db.UserAnswers
                .AsNoTracking()
                .Where(answer =>
                    answer.UserId == userId &&
                    answer.QuizSessionId == quizSessionId &&
                    issuedQuestionIds.Contains(answer.QuestionId))
                .Select(answer => answer.QuestionId)
                .Distinct()
                .CountAsync(cancellationToken);

            if (answeredQuestionCount >= issuedQuestionIds.Count)
                return null;
        }

        return session;
    }

    private static IResult QuizSessionNotFoundResult()
        => Results.NotFound(new
        {
            errorCode = "QUIZ_SESSION_NOT_FOUND",
            message = "The quiz session is unknown, not owned by the caller, expired, completed, or did not issue this question."
        });

    private static async Task<AnswerAttemptResult> ProcessAnswerAttemptWithinTransactionAsync(
        ApiDbContext db,
        XpTrackingService xpTrackingService,
        string userId,
        AnswerAttemptInput input,
        bool enableAntiCheat,
        CancellationToken cancellationToken)
    {
        var existingAnswer = await db.UserAnswers
            .AsNoTracking()
            .FirstOrDefaultAsync(x =>
                x.UserId == userId &&
                x.QuestionId == input.QuestionId &&
                x.AnsweredAt == input.AnsweredAtUtc, cancellationToken);

        if (existingAnswer != null)
        {
            var existingAudit = await db.UserAnswerAudits
                .AsNoTracking()
                .Where(a =>
                    a.UserId == userId &&
                    a.QuestionId == input.QuestionId &&
                    a.AnsweredAt == input.AnsweredAtUtc)
                .OrderByDescending(a => a.Id)
                .FirstOrDefaultAsync(cancellationToken);

            var existingProfileXp = existingAudit?.TotalXpAfterAward ?? await db.UserProfiles
                .Where(p => p.UserId == userId)
                .Select(p => p.Xp)
                .FirstOrDefaultAsync(cancellationToken);

            return new AnswerAttemptResult(
                WasImported: false,
                IsCorrect: existingAnswer.IsCorrect,
                IsFirstTimeCorrect: existingAudit?.IsFirstTimeCorrect ?? false,
                AwardedXp: existingAudit?.AwardedXp ?? 0,
                TotalXpAfterAward: existingProfileXp,
                IngestItem: null,
                SessionReward: await LoadReplayedDailyQuizRewardAsync(db, userId, input, cancellationToken));
        }

        var isCorrect = EvaluateAnswerCorrectness(input.Question, input.AnswerText);
        var stat = await GetOrCreateUserQuestionStatForUpdateAsync(db, userId, input.QuestionId, cancellationToken);
        var isFirstTimeCorrect = isCorrect && stat.CorrectAttempts == 0;

        stat.Attempts++;
        if (isCorrect)
            stat.CorrectAttempts++;
        if (stat.LastAttemptAt == null || input.AnsweredAtUtc > stat.LastAttemptAt)
            stat.LastAttemptAt = input.AnsweredAtUtc;

        var profile = await db.UserProfiles
            .FirstOrDefaultAsync(p => p.UserId == userId, cancellationToken);
        if (profile == null)
            throw new InvalidOperationException($"User profile not found: {userId}");

        var activityDay = DateOnly.FromDateTime(input.AnsweredAtUtc);
        if (profile.LastActivityDay == null || activityDay > profile.LastActivityDay)
            profile.LastActivityDay = activityDay;
        profile.UpdatedAt = DateTime.UtcNow;

        var reason = "not_eligible";
        var requestedXp = 0;
        if (isCorrect && isFirstTimeCorrect)
        {
            requestedXp = 10;
            reason = "awarded";
        }
        else if (isCorrect)
        {
            reason = "already_awarded";
        }

        if (enableAntiCheat && requestedXp > 0 && IsSuspectedCheat(input))
        {
            requestedXp = 0;
            reason = "suspected_cheat";
        }

        XpAwardResult xpAwardResult;
        if (requestedXp > 0)
        {
            xpAwardResult = await xpTrackingService.AddXpWithinTransactionAsync(
                userId,
                requestedXp,
                input.HintUsed,
                input.Source,
                db,
                cancellationToken);
            reason = xpAwardResult.Reason;
        }
        else
        {
            xpAwardResult = new XpAwardResult(0, profile.Xp, reason, 0);
        }

        var sessionReward = await TryGrantDailyQuizRewardAsync(db, userId, input, profile, cancellationToken);

        db.UserAnswers.Add(new UserAnswer
        {
            UserId = userId,
            QuestionId = input.QuestionId,
            QuizSessionId = input.QuizSessionId,
            Answer = input.AnswerText,
            IsCorrect = isCorrect,
            TimeSpentSeconds = input.TimeSpentSeconds,
            AnsweredAt = input.AnsweredAtUtc
        });

        db.UserAnswerAudits.Add(new UserAnswerAudit
        {
            UserId = userId,
            QuestionId = input.QuestionId,
            Source = input.Source,
            IsOffline = input.IsOffline,
            ClientId = input.ClientId,
            Answer = input.AnswerText,
            IsCorrect = isCorrect,
            IsFirstTimeCorrect = isFirstTimeCorrect,
            AwardedXp = xpAwardResult.AwardedXp,
            TotalXpAfterAward = xpAwardResult.TotalXpAfterAward,
            Reason = reason,
            AnsweredAt = input.AnsweredAtUtc,
            CreatedAt = DateTime.UtcNow
        });

        var ingestItem = new QuizAttemptIngestItem(
            AttemptKey: BuildQuizAttemptIngestKey(
                userId,
                input.QuizSessionId,
                input.QuestionId,
                input.AnsweredAtUtc,
                input.Source),
            QuizId: input.QuizSessionId,
            QuestionId: input.QuestionId,
            SubtopicId: input.Question.SubtopicId,
            Correct: isCorrect,
            TimeSpentMs: Math.Max(0, input.TimeSpentSeconds) * 1000,
            CreatedAtUtc: input.AnsweredAtUtc);

        QuizAttemptIngestOutbox.Enqueue(
            db,
            new QuizAttemptIngestRequested(
                userId,
                ingestItem.AttemptKey,
                ingestItem.QuizId,
                ingestItem.QuestionId,
                ingestItem.SubtopicId,
                ingestItem.Correct,
                ingestItem.TimeSpentMs,
                ingestItem.CreatedAtUtc));

        return new AnswerAttemptResult(
            WasImported: true,
            IsCorrect: isCorrect,
            IsFirstTimeCorrect: isFirstTimeCorrect,
            AwardedXp: xpAwardResult.AwardedXp,
            TotalXpAfterAward: xpAwardResult.TotalXpAfterAward,
            IngestItem: ingestItem,
            SessionReward: sessionReward);
    }

    // Daily quiz reward: the answer that completes a classic quiz session earns 10 coins, once per user per UTC day.
    // It is granted in the shared settlement path, so live, batch and offline completions all count. Concurrent
    // completions are serialised by the answer transaction (SERIALIZABLE with retry): the loser retries, sees the
    // winner's answer, and grants only if its own answer is the completing one and no reward exists for the day.
    private static async Task<QuizSessionRewardDto?> TryGrantDailyQuizRewardAsync(
        ApiDbContext db,
        string userId,
        AnswerAttemptInput input,
        UserProfile profile,
        CancellationToken cancellationToken)
    {
        var session = await db.QuizSessions
            .AsNoTracking()
            .FirstOrDefaultAsync(s => s.Id == input.QuizSessionId && s.UserId == userId, cancellationToken);
        if (session is null)
            return null;

        var issued = session.GetIssuedQuestionIds().ToHashSet();
        if (issued.Count < DailyQuizReward.MinimumQuestions || !issued.Contains(input.QuestionId))
            return null;

        var answered = (await db.UserAnswers
                .AsNoTracking()
                .Where(a => a.UserId == userId && a.QuizSessionId == input.QuizSessionId)
                .Select(a => a.QuestionId)
                .Distinct()
                .ToListAsync(cancellationToken))
            .ToHashSet();
        answered.UnionWith(db.UserAnswers.Local
            .Where(a => a.UserId == userId && a.QuizSessionId == input.QuizSessionId)
            .Select(a => a.QuestionId));

        // Only the first answer to a question counts toward completion.
        if (answered.Contains(input.QuestionId))
            return null;
        answered.Add(input.QuestionId);
        if (!issued.IsSubsetOf(answered))
            return null;

        var now = DateTime.UtcNow;
        var dayKey = DailyQuizReward.IdempotencyKeyFor(DateOnly.FromDateTime(now));
        var operationId = DailyQuizReward.OperationIdFor(input.QuizSessionId);
        var answerKey = DailyQuizReward.AnswerKeyFor(input.QuestionId, input.AnsweredAtUtc);
        var balanceAfter = profile.Coins + DailyQuizReward.Coins;
        var resultJson = JsonSerializer.Serialize(new
        {
            coins = DailyQuizReward.Coins,
            coinsBalance = balanceAfter,
            answerKey
        });
        var requestJson = JsonSerializer.Serialize(new
        {
            quizSessionId = input.QuizSessionId,
            questionId = input.QuestionId
        });
        var requestHash = Convert.ToHexString(
            System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(answerKey)));

        if (db.Database.IsNpgsql())
        {
            // Postgres-only SQL (jsonb casts, ON CONFLICT). Other providers, including the SQLite and InMemory
            // test providers, take the EF path below.
            // ON CONFLICT DO NOTHING: a duplicate day or session key must not fail the answer. A failed INSERT
            // would abort the Postgres transaction, so zero rows inserted means the reward was already granted.
            var inserted = await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO economy_transactions
                    ("Id", "UserId", "IdempotencyKey", "OperationId", "TransactionType", "Status", "RequestHash",
                     "RequestJson", "ResultJson", "CreatedAtUtc", "CompletedAtUtc", "UpdatedAtUtc", "AttemptCount")
                VALUES
                    ({Guid.NewGuid()}, {userId}, {dayKey}, {operationId}, {DailyQuizReward.TransactionType},
                     'Completed', {requestHash}, {requestJson}::jsonb, {resultJson}::jsonb, {now}, {now}, {now}, 0)
                ON CONFLICT DO NOTHING
                """, cancellationToken);
            if (inserted == 0)
                return null;
        }
        else
        {
            var alreadyGranted = await db.EconomyTransactions.AnyAsync(e =>
                e.UserId == userId &&
                e.TransactionType == DailyQuizReward.TransactionType &&
                (e.IdempotencyKey == dayKey || e.OperationId == operationId), cancellationToken);
            if (alreadyGranted)
                return null;

            db.EconomyTransactions.Add(new EconomyTransaction
            {
                UserId = userId,
                IdempotencyKey = dayKey,
                OperationId = operationId,
                TransactionType = DailyQuizReward.TransactionType,
                Status = EconomyTransactionStatus.Completed,
                RequestHash = requestHash,
                RequestJson = requestJson,
                ResultJson = resultJson,
                CreatedAtUtc = now,
                CompletedAtUtc = now,
                UpdatedAtUtc = now
            });
        }

        profile.Coins = balanceAfter;
        profile.TotalCoinsEarned += DailyQuizReward.Coins;
        return new QuizSessionRewardDto(DailyQuizReward.Coins, balanceAfter);
    }

    // A replay of the completing answer returns the reward stored when it was granted, and grants nothing.
    // Any other answer in the session returns null.
    private static async Task<QuizSessionRewardDto?> LoadReplayedDailyQuizRewardAsync(
        ApiDbContext db,
        string userId,
        AnswerAttemptInput input,
        CancellationToken cancellationToken)
    {
        var operationId = DailyQuizReward.OperationIdFor(input.QuizSessionId);
        var resultJson = await db.EconomyTransactions
            .AsNoTracking()
            .Where(e => e.UserId == userId &&
                        e.TransactionType == DailyQuizReward.TransactionType &&
                        e.OperationId == operationId)
            .Select(e => e.ResultJson)
            .FirstOrDefaultAsync(cancellationToken);
        if (string.IsNullOrWhiteSpace(resultJson))
            return null;

        using var document = JsonDocument.Parse(resultJson);
        var root = document.RootElement;
        var answerKey = DailyQuizReward.AnswerKeyFor(input.QuestionId, input.AnsweredAtUtc);
        if (!root.TryGetProperty("answerKey", out var storedKey) || storedKey.GetString() != answerKey)
            return null;

        return new QuizSessionRewardDto(
            root.GetProperty("coins").GetInt32(),
            root.GetProperty("coinsBalance").GetInt32());
    }

    private static async Task<UserQuestionStat> GetOrCreateUserQuestionStatForUpdateAsync(
        ApiDbContext db,
        string userId,
        int questionId,
        CancellationToken cancellationToken)
    {
        UserQuestionStat? existing;
        var supportsForUpdate = (db.Database.ProviderName ?? string.Empty)
            .Contains("Npgsql", StringComparison.OrdinalIgnoreCase);
        if (supportsForUpdate)
        {
            existing = await db.UserQuestionStats
                .FromSqlInterpolated($@"SELECT * FROM ""UserQuestionStats"" WHERE ""UserId"" = {userId} AND ""QuestionId"" = {questionId} FOR UPDATE")
                .FirstOrDefaultAsync(cancellationToken);
        }
        else
        {
            existing = await db.UserQuestionStats
                .FirstOrDefaultAsync(
                    x => x.UserId == userId && x.QuestionId == questionId,
                    cancellationToken);
        }

        if (existing != null)
            return existing;

        var created = new UserQuestionStat
        {
            UserId = userId,
            QuestionId = questionId,
            Attempts = 0,
            CorrectAttempts = 0
        };

        db.UserQuestionStats.Add(created);
        try
        {
            await db.SaveChangesAsync(cancellationToken);
            return created;
        }
        catch (DbUpdateException)
        {
            db.Entry(created).State = EntityState.Detached;
            if (supportsForUpdate)
            {
                return await db.UserQuestionStats
                    .FromSqlInterpolated($@"SELECT * FROM ""UserQuestionStats"" WHERE ""UserId"" = {userId} AND ""QuestionId"" = {questionId} FOR UPDATE")
                    .SingleAsync(cancellationToken);
            }

            return await db.UserQuestionStats
                .SingleAsync(
                    x => x.UserId == userId && x.QuestionId == questionId,
                    cancellationToken);
        }
    }

    private static bool EvaluateAnswerCorrectness(Question question, string answerText)
    {
        int.TryParse(answerText, out var selectedOptionId);

        return question.Type == "multiple_choice"
            ? question.Options.Any(o =>
                o.IsCorrect && (
                    o.Text == answerText ||
                    (selectedOptionId > 0 && o.Id == selectedOptionId)))
            : question.CorrectAnswer != null && question.CorrectAnswer.Trim()
                .Equals(answerText.Trim(), StringComparison.OrdinalIgnoreCase);
    }

    private static bool IsSuspectedCheat(AnswerAttemptInput input)
    {
        if (!input.IsOffline && input.TimeSpentSeconds <= 0)
            return true;

        if (input.IsOffline &&
            !OfflineAnswerTimestampPolicy.IsWithinAcceptedWindow(input.AnsweredAtUtc, DateTime.UtcNow))
            return true;

        return false;
    }

    // ?? Helper za racunanje XP, Level i Streak
    private static async Task<(int Xp, int Level, int Streak)> CalculateUserOverview(
        ApiDbContext db, 
        string userId)
    {
        var profile = await db.UserProfiles
            .FirstOrDefaultAsync(p => p.UserId == userId);

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        if (profile != null)
        {
            var roll = StreakRoller.Apply(profile, today);
            if (roll != null)
                await db.SaveChangesAsync();
        }

        int streak = profile?.Streak ?? 0;
        return (profile?.Xp ?? 0, profile?.Level ?? 1, streak);
    }

    private static async Task<HashSet<string>> LoadExistingAnswerKeysAsync(
        ApiDbContext db,
        string userId,
        IReadOnlyCollection<OfflineAnswerDto> answers,
        CancellationToken cancellationToken)
    {
        if (answers.Count == 0)
        {
            return new HashSet<string>(StringComparer.Ordinal);
        }

        var questionIds = answers.Select(x => x.QuestionId).Distinct().ToList();
        var minAnsweredAt = answers.Min(x => x.AnsweredAt);
        var maxAnsweredAt = answers.Max(x => x.AnsweredAt);

        var existing = await db.UserAnswers
            .AsNoTracking()
            .Where(x =>
                x.UserId == userId &&
                questionIds.Contains(x.QuestionId) &&
                x.AnsweredAt >= minAnsweredAt &&
                x.AnsweredAt <= maxAnsweredAt)
            .Select(x => new { x.QuestionId, x.AnsweredAt })
            .ToListAsync(cancellationToken);

        return existing
            .Select(x => BuildAnswerKey(x.QuestionId, x.AnsweredAt))
            .ToHashSet(StringComparer.Ordinal);
    }

    private static string BuildAnswerKey(int questionId, DateTime answeredAt)
        => $"{questionId}:{answeredAt.Ticks}";

    private static string BuildQuizAttemptIngestKey(
        string userId,
        Guid quizSessionId,
        int questionId,
        DateTime answeredAtUtc,
        string source)
        => $"{source}:{userId}:{quizSessionId:N}:{questionId}:{answeredAtUtc.Ticks}";

    // ?? Helper za resolving user language
    private static async Task<string> ResolveUserLang(
        ApiDbContext db,
        HttpContext ctx,
        string userId,
        CancellationToken ct)
    {
        var cacheKey = $"req:user-settings:{userId}";
        UserSettings? settings = null;
        if (ctx.Items.TryGetValue(cacheKey, out var cached) && cached is UserSettings cachedSettings)
        {
            settings = cachedSettings;
        }
        else
        {
            settings = await db.UserSettings
                .AsNoTracking()
                .FirstOrDefaultAsync(s => s.UserId == userId, ct);
            if (settings is not null)
            {
                ctx.Items[cacheKey] = settings;
            }
        }

        var acceptLang = ctx.Request.Headers.AcceptLanguage.ToString();
        return TranslationHelper.ResolveLanguage(settings?.LanguageCode ?? settings?.Language, acceptLang);
    }

    private static int NormalizeQuizQuestionCount(int requestedCount)
    {
        if (requestedCount < MinQuizQuestionCount)
        {
            return MinQuizQuestionCount;
        }

        return Math.Min(requestedCount, MaxQuizQuestionCount);
    }

    private static int? ParseTopicIdFromTopic(string topic)
    {
        if (string.IsNullOrWhiteSpace(topic))
            return null;

        var parts = topic.Split('_', StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length == 0)
            return null;

        if (int.TryParse(parts[^1], out var parsed) && parsed > 0)
            return parsed;

        return null;
    }

    private static bool TryGetInt(JsonElement json, string property, out int value)
    {
        value = 0;
        if (!json.TryGetProperty(property, out var p))
            return false;

        if (p.ValueKind == JsonValueKind.Number && p.TryGetInt32(out value))
            return true;

        if (p.ValueKind == JsonValueKind.String && int.TryParse(p.GetString(), out var parsed))
        {
            value = parsed;
            return true;
        }

        return false;
    }

    private static bool TryGetBool(JsonElement json, string property, out bool value)
    {
        value = false;
        if (!json.TryGetProperty(property, out var p))
            return false;

        if (p.ValueKind == JsonValueKind.True || p.ValueKind == JsonValueKind.False)
        {
            value = p.GetBoolean();
            return true;
        }

        if (p.ValueKind == JsonValueKind.String && bool.TryParse(p.GetString(), out var parsed))
        {
            value = parsed;
            return true;
        }

        return false;
    }

    private static bool TryGetString(JsonElement json, string property, out string? value)
    {
        value = null;
        if (!json.TryGetProperty(property, out var p))
            return false;
        if (p.ValueKind != JsonValueKind.String)
            return false;

        value = p.GetString();
        return !string.IsNullOrWhiteSpace(value);
    }

    private static bool TryGetAnswer(JsonElement json, out string? value)
    {
        value = null;

        // Preferred modern key.
        if (json.TryGetProperty("answer", out var answerNode))
        {
            if (answerNode.ValueKind == JsonValueKind.String)
            {
                value = answerNode.GetString();
                return !string.IsNullOrWhiteSpace(value);
            }

            if (answerNode.ValueKind == JsonValueKind.Number)
            {
                if (answerNode.TryGetInt32(out var answerId) && answerId > 0)
                {
                    value = answerId.ToString();
                    return true;
                }

                var raw = answerNode.GetRawText();
                if (!string.IsNullOrWhiteSpace(raw))
                {
                    value = raw.Trim();
                    return true;
                }
            }
        }

        // Legacy client keys.
        foreach (var key in new[] { "selectedOptionId", "answerId", "selectedAnswerId", "optionId" })
        {
            if (TryGetInt(json, key, out var id) && id > 0)
            {
                value = id.ToString();
                return true;
            }
        }

        return false;
    }

    private sealed record AnswerAttemptInput(
        Question Question,
        int QuestionId,
        string AnswerText,
        int TimeSpentSeconds,
        DateTime AnsweredAtUtc,
        bool IsOffline,
        string Source,
        string? ClientId,
        bool HintUsed,
        Guid QuizSessionId);

    private sealed record AnswerAttemptResult(
        bool WasImported,
        bool IsCorrect,
        bool IsFirstTimeCorrect,
        int AwardedXp,
        int TotalXpAfterAward,
        QuizAttemptIngestItem? IngestItem,
        QuizSessionRewardDto? SessionReward = null);

    private sealed record SingleAnswerTransactionResult(
        AnswerAttemptResult? AttemptResult,
        Question? Question,
        bool QuestionMissing = false,
        string? ResponseLocale = null,
        IssuedMathVisualSnapshot? MathVisual = null);

    private sealed record IdempotentQuizAnswerResult(
        AnswerAttemptResult? AttemptResult,
        SubmitAnswerResponse? ResponseBody,
        bool ShouldIngest,
        bool IsReplay = false,
        IResult? ReplayResult = null)
    {
        public static IdempotentQuizAnswerResult FromReplay(string? resultJson, int httpStatus)
        {
            return new IdempotentQuizAnswerResult(
                null,
                null,
                ShouldIngest: false,
                IsReplay: true,
                ReplayResult: QuizEndpointHelpers.ReplayStoredJson(resultJson, httpStatus));
        }
    }

    private sealed class IdempotentQuizAnswerEarlyReturnException(IResult result) : Exception
    {
        public IResult Result { get; } = result;
    }

    private sealed record OfflineBatchTransactionResult(int ImportedCount, bool SessionRejected = false);
}






