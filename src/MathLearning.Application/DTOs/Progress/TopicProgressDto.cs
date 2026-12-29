namespace MathLearning.Application.DTOs.Progress;

public record TopicProgressDto(
    int TopicId,
    string Name,
    double Accuracy,
    bool Unlocked,
    int PlayableQuestionCount,
    bool CanStartQuiz,
    // Set only when the topic is locked by progress: the previous playable topic and the accuracy that opens it.
    string? UnlockAfterTopicName = null,
    double? UnlockAccuracy = null
);
