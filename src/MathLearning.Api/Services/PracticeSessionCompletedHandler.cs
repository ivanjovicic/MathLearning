using MathLearning.Domain.Events;
using MathLearning.Infrastructure.Services.EventBus;

namespace MathLearning.Api.Services;

public sealed class PracticeSessionCompletedHandler : IEventHandler<PracticeSessionCompleted>
{
    private readonly IPracticeBackgroundJobs backgroundJobs;

    public PracticeSessionCompletedHandler(IPracticeBackgroundJobs backgroundJobs)
    {
        this.backgroundJobs = backgroundJobs;
    }

    public Task Handle(PracticeSessionCompleted ev, CancellationToken ct) =>
        backgroundJobs.EnqueuePostSessionJobsAsync(ev.UserId, ev.SessionId, ct);
}
