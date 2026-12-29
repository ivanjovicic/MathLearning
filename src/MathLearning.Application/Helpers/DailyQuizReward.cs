using System.Globalization;

namespace MathLearning.Application.Helpers;

// Daily quiz reward: 20 coins, granted on the answer that completes a classic quiz session of at least
// MinimumQuestions questions. Once per user per UTC day, whatever the score. No XP. No client claim.
public static class DailyQuizReward
{
    public const int Coins = 20;

    // A shorter quiz neither earns the reward nor uses up the day's reward.
    public const int MinimumQuestions = 5;

    // Economy transaction type and the key/operation shapes used to make the grant once per day and once per session.
    public const string TransactionType = "quiz_reward";

    public static string IdempotencyKeyFor(DateOnly utcDay)
        => $"quiz_reward:{utcDay.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture)}";

    public static string OperationIdFor(Guid quizSessionId)
        => $"quiz-session:{quizSessionId:N}";

    // Identifies the completing answer, so a replay of that answer returns the same reward and nothing else.
    public static string AnswerKeyFor(int questionId, DateTime answeredAtUtc)
        => $"{questionId}|{answeredAtUtc.ToString("O", CultureInfo.InvariantCulture)}";
}
