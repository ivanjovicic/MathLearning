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
    /// The issued correct option id, from the same snapshot that graded the answer.
    /// Only this response carries it: quiz start never does. Null for open-answer questions
    /// and for multiple-choice questions with no single correct option.
    /// </summary>
    int? CorrectOptionId = null
);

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
