using System.Security.Cryptography;
using System.Text;

namespace MathLearning.Application.Helpers;

/// <summary>
/// Builds the non-empty, unique <c>quiz_attempt.attempt_key</c> that every writer of a settled
/// answer must supply. The column is required and has a table-wide unique index, so an empty or
/// repeated key fails the second insert. Format matches the quiz attempt ingest key:
/// <c>{source}:{userId}:{quizSessionId:N}:{questionId}:{answeredAtUtc.Ticks}</c>.
/// </summary>
public static class QuizAttemptKey
{
    public const int MaxLength = 160;

    public static string Build(
        string source,
        string userId,
        Guid quizSessionId,
        int questionId,
        DateTime answeredAtUtc)
    {
        var key = $"{source}:{userId}:{quizSessionId:N}:{questionId}:{answeredAtUtc.Ticks}";
        if (key.Length <= MaxLength)
            return key;

        // Unusually long user ids would exceed the column limit. Hash the user id instead, which
        // keeps the key unique and within 160 characters.
        var userHash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(userId)));
        return $"{source}:{userHash}:{quizSessionId:N}:{questionId}:{answeredAtUtc.Ticks}";
    }
}
