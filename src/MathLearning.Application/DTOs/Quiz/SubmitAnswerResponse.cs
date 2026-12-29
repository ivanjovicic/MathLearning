using System.Text.Json.Serialization;

namespace MathLearning.Application.DTOs.Quiz;

public record SubmitAnswerResponse(
    bool IsCorrect,
    string? Explanation,
    List<StepExplanationDto>? Steps = null,
    bool IsFirstTimeCorrect = false,
    int AwardedXp = 0,
    int TotalXp = 0,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    IssuedMathVisualDto? MathVisual = null,
    /// <summary>
    /// Id of the single correct option that graded this settled answer. Omitted when null: open-answer
    /// questions and multiple-choice questions without exactly one correct option. Only settled
    /// answers carry it; quiz start and question payloads never do.
    /// </summary>
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    int? CorrectOptionId = null,
    /// <summary>
    /// Daily quiz reward. Present only on the answer that completes a classic quiz session and earns that day's
    /// reward (10 coins, once per UTC day). A replay of that answer returns the same value. Omitted otherwise.
    /// </summary>
    [property: JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    QuizSessionRewardDto? SessionReward = null
);

public record QuizSessionRewardDto(int Coins, int CoinsBalance);

public record IssuedMathVisualDto(
    int SchemaVersion,
    int QuestionId,
    int IssuedQuestionVersion,
    string ReviewedContentHash,
    string TemplateId,
    int TemplateVersion,
    string Locale,
    string Operation,
    string TaskShape,
    int Rows,
    int Columns,
    string VisualAidType,
    int[] Groups,
    IssuedMathVisualStepDto[] ExplanationSteps,
    string RevealStage,
    string AnswerSettlement);

public record IssuedMathVisualStepDto(int Order, string Text);
