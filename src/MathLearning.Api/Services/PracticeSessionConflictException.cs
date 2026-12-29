namespace MathLearning.Api.Services;

/// <summary>
/// A known practice-session state conflict: the session is no longer active, or a settled
/// item was answered with a different payload. The only practice error that maps to HTTP 409.
/// Any other <see cref="InvalidOperationException"/> is an unexpected failure.
/// </summary>
public sealed class PracticeSessionConflictException : Exception
{
    public PracticeSessionConflictException(string message)
        : base(message)
    {
    }

    public PracticeSessionConflictException(string message, Exception innerException)
        : base(message, innerException)
    {
    }
}
