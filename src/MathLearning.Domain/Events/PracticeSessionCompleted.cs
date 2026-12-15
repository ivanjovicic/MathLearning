namespace MathLearning.Domain.Events;

public sealed record PracticeSessionCompleted(string UserId, Guid SessionId) : DomainEventBase;
