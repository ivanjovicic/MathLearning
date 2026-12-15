using System.Security.Cryptography;
using System.Text;

namespace MathLearning.Tests.Contracts;

/// <summary>
/// CONTRACT_MODEL only: an isolated in-memory state machine for the proposed
/// deletion contract. It does not exercise HTTP, EF, a provider, or production cleanup.
/// </summary>
public sealed class AccountDeletionContractModelTests
{
    [Fact]
    public void ContractModel_NormalRequestLifecycle_FreezesThenCompletes()
    {
        var model = new DeletionModel(["account-data", "files"]);
        var request = model.Request("user-a", "key-1", "receipt-a").Request!;

        Assert.Equal(DeletionStatus.Requested, request.Status);
        Assert.False(model.CanAcceptMutation("user-a"));
        Assert.True(model.StartProcessing("user-a", request.Id));
        Assert.Equal(DeletionStatus.Processing, request.Status);
        Assert.True(model.RecordCleanupStep("user-a", request.Id, "account-data", succeeded: true));
        Assert.True(model.RecordCleanupStep("user-a", request.Id, "files", succeeded: true));
        Assert.True(model.Complete("user-a", request.Id));
        Assert.Equal(DeletionStatus.Completed, request.Status);
        Assert.False(model.CanAcceptMutation("user-a"));
    }

    [Fact]
    public void ContractModel_DuplicateRequest_ReplaysSameRequest()
    {
        var model = new DeletionModel(["account-data"]);
        var first = model.Request("user-a", "stable-key", "receipt-a");
        var replay = model.Request("user-a", "stable-key", "receipt-a");

        Assert.True(first.Accepted);
        Assert.True(replay.Accepted);
        Assert.Same(first.Request, replay.Request);
        Assert.Equal(1, model.RequestCount);
    }

    [Fact]
    public void ContractModel_ReusedIdempotencyKeyWithDifferentPayload_IsRejected()
    {
        var model = new DeletionModel(["account-data"]);
        var first = model.Request("user-a", "stable-key", "receipt-a", "payload-a");
        var conflict = model.Request("user-a", "stable-key", "receipt-a", "payload-b");

        Assert.True(first.Accepted);
        Assert.False(conflict.Accepted);
        Assert.Null(conflict.Request);
        Assert.Equal("request-unavailable", conflict.Error);
        Assert.Equal(1, model.RequestCount);
    }

    [Fact]
    public void ContractModel_CrossUserAccess_IsDeniedWithoutRevealingRequest()
    {
        var model = new DeletionModel(["account-data"]);
        var request = model.Request("user-a", "stable-key", "receipt-a").Request!;

        Assert.Null(model.GetStatusForAuthenticatedUser("user-b", request.Id));
        Assert.False(model.Cancel("user-b", request.Id));
        Assert.False(model.StartProcessing("user-b", request.Id));
        Assert.Equal(DeletionStatus.Requested, request.Status);
    }

    [Fact]
    public async Task ContractModel_CancelAndProcessorClaimRace_HasExactlyOneWinner()
    {
        var model = new DeletionModel(["account-data"]);
        var request = model.Request("user-a", "stable-key", "receipt-a").Request!;

        var cancel = Task.Run(() => model.Cancel("user-a", request.Id));
        var claim = Task.Run(() => model.StartProcessing("user-a", request.Id));
        var results = await Task.WhenAll(cancel, claim);

        Assert.NotEqual(results[0], results[1]);
        Assert.True(request.Status is DeletionStatus.Cancelled or DeletionStatus.Processing);
        Assert.Equal(results[0] ? DeletionStatus.Cancelled : DeletionStatus.Processing, request.Status);
    }

    [Fact]
    public void ContractModel_InvalidStateTransitions_AreRejected()
    {
        var model = new DeletionModel(["account-data"]);
        var request = model.Request("user-a", "stable-key", "receipt-a").Request!;

        Assert.False(model.Complete("user-a", request.Id));
        Assert.False(model.Retry("user-a", request.Id));
        Assert.False(model.RecordCleanupStep("user-a", request.Id, "account-data", succeeded: true));
        Assert.True(model.StartProcessing("user-a", request.Id));
        Assert.False(model.Cancel("user-a", request.Id));
        Assert.True(model.RecordCleanupStep("user-a", request.Id, "account-data", succeeded: true));
        Assert.True(model.Complete("user-a", request.Id));
        Assert.False(model.StartProcessing("user-a", request.Id));
        Assert.False(model.Cancel("user-a", request.Id));
        Assert.False(model.Retry("user-a", request.Id));
    }

    [Fact]
    public void ContractModel_PartialFailure_RetrySkipsCompletedCleanupSteps()
    {
        var model = new DeletionModel(["account-data", "files"]);
        var request = model.Request("user-a", "stable-key", "receipt-a").Request!;
        Assert.True(model.StartProcessing("user-a", request.Id));

        Assert.True(model.RecordCleanupStep("user-a", request.Id, "account-data", succeeded: true));
        Assert.False(model.RecordCleanupStep("user-a", request.Id, "files", succeeded: false));
        Assert.Equal(DeletionStatus.Failed, request.Status);
        Assert.False(model.Complete("user-a", request.Id));

        Assert.True(model.Retry("user-a", request.Id));
        Assert.False(model.RecordCleanupStep("user-a", request.Id, "account-data", succeeded: true));
        Assert.True(model.RecordCleanupStep("user-a", request.Id, "files", succeeded: true));
        Assert.True(model.Complete("user-a", request.Id));
        Assert.Equal(DeletionStatus.Completed, request.Status);
        Assert.Equal(1, model.CleanupApplyCount("account-data"));
        Assert.Equal(1, model.CleanupApplyCount("files"));
    }

    [Fact]
    public void ContractModel_StatusCapability_AllowsStatusAfterSessionRevocation()
    {
        var model = new DeletionModel(["account-data"]);
        const string receipt = "high-entropy-capability-for-model";
        var request = model.Request("user-a", "stable-key", receipt).Request!;

        Assert.True(request.SessionsRevoked);
        Assert.Equal(DeletionStatus.Requested, model.GetStatusByCapability(receipt));
        Assert.Null(model.GetStatusByCapability("invalid-capability"));
        Assert.DoesNotContain(receipt, request.StatusCapabilityHash);
    }

    [Fact]
    public void ContractModel_CancelledRequest_UnfreezesWritesAndAllowsNewRequest()
    {
        var model = new DeletionModel(["account-data"]);
        var request = model.Request("user-a", "stable-key", "receipt-a").Request!;

        Assert.False(model.CanAcceptMutation("user-a"));
        Assert.True(model.Cancel("user-a", request.Id));
        Assert.True(model.CanAcceptMutation("user-a"));
        Assert.True(model.Request("user-a", "new-key", "receipt-b").Accepted);
        Assert.False(model.CanAcceptMutation("user-a"));
    }

    private enum DeletionStatus
    {
        Requested,
        Processing,
        Completed,
        Failed,
        Cancelled
    }

    private sealed class DeletionRequest
    {
        public required Guid Id { get; init; }
        public required string UserId { get; init; }
        public required string IdempotencyKeyHash { get; init; }
        public required string PayloadHash { get; init; }
        public required string StatusCapabilityHash { get; init; }
        public DeletionStatus Status { get; set; } = DeletionStatus.Requested;
        public bool SessionsRevoked { get; init; } = true;
        public HashSet<string> CompletedSteps { get; } = new(StringComparer.Ordinal);
    }

    private sealed record RequestResult(bool Accepted, DeletionRequest? Request, string? Error);

    private sealed class DeletionModel(IReadOnlyCollection<string> requiredSteps)
    {
        private readonly object gate = new();
        private readonly List<DeletionRequest> requests = [];
        private readonly Dictionary<string, int> cleanupApplyCounts = new(StringComparer.Ordinal);
        private readonly HashSet<string> required = requiredSteps.ToHashSet(StringComparer.Ordinal);

        public int RequestCount
        {
            get
            {
                lock (gate) return requests.Count;
            }
        }

        public RequestResult Request(
            string authenticatedUserId,
            string idempotencyKey,
            string statusCapability,
            string normalizedPayload = "delete-account-v1")
        {
            lock (gate)
            {
                var idempotencyKeyHash = Hash(idempotencyKey);
                var payloadHash = Hash(normalizedPayload);
                var prior = requests.FirstOrDefault(x =>
                    x.UserId == authenticatedUserId && x.IdempotencyKeyHash == idempotencyKeyHash);
                if (prior is not null)
                {
                    return prior.PayloadHash == payloadHash
                        ? new RequestResult(true, prior, null)
                        : new RequestResult(false, null, "request-unavailable");
                }

                var active = requests.FirstOrDefault(x => x.UserId == authenticatedUserId &&
                    x.Status is DeletionStatus.Requested or DeletionStatus.Processing or DeletionStatus.Failed or DeletionStatus.Completed);
                if (active is not null)
                {
                    return new RequestResult(false, null, "request-unavailable");
                }

                var request = new DeletionRequest
                {
                    Id = Guid.NewGuid(),
                    UserId = authenticatedUserId,
                    IdempotencyKeyHash = idempotencyKeyHash,
                    PayloadHash = payloadHash,
                    StatusCapabilityHash = Hash(statusCapability)
                };
                requests.Add(request);
                return new RequestResult(true, request, null);
            }
        }

        public DeletionStatus? GetStatusForAuthenticatedUser(string authenticatedUserId, Guid requestId)
        {
            lock (gate)
            {
                return requests.FirstOrDefault(x => x.Id == requestId && x.UserId == authenticatedUserId)?.Status;
            }
        }

        public DeletionStatus? GetStatusByCapability(string capability)
        {
            lock (gate)
            {
                var hash = Hash(capability);
                return requests.FirstOrDefault(x => FixedTimeEquals(x.StatusCapabilityHash, hash))?.Status;
            }
        }

        public bool CanAcceptMutation(string authenticatedUserId)
        {
            lock (gate)
            {
                return !requests.Any(x => x.UserId == authenticatedUserId && x.Status != DeletionStatus.Cancelled);
            }
        }

        public bool Cancel(string authenticatedUserId, Guid requestId)
            => Transition(authenticatedUserId, requestId, DeletionStatus.Requested, DeletionStatus.Cancelled);

        public bool StartProcessing(string authenticatedUserId, Guid requestId)
            => Transition(authenticatedUserId, requestId, DeletionStatus.Requested, DeletionStatus.Processing);

        public bool Retry(string authenticatedUserId, Guid requestId)
            => Transition(authenticatedUserId, requestId, DeletionStatus.Failed, DeletionStatus.Processing);

        public bool RecordCleanupStep(string authenticatedUserId, Guid requestId, string step, bool succeeded)
        {
            lock (gate)
            {
                var request = FindOwned(authenticatedUserId, requestId);
                if (request?.Status != DeletionStatus.Processing || !required.Contains(step)) return false;
                if (!succeeded)
                {
                    request.Status = DeletionStatus.Failed;
                    return false;
                }

                if (!request.CompletedSteps.Add(step)) return false;
                cleanupApplyCounts[step] = cleanupApplyCounts.GetValueOrDefault(step) + 1;
                return true;
            }
        }

        public bool Complete(string authenticatedUserId, Guid requestId)
        {
            lock (gate)
            {
                var request = FindOwned(authenticatedUserId, requestId);
                if (request?.Status != DeletionStatus.Processing || !required.SetEquals(request.CompletedSteps)) return false;
                request.Status = DeletionStatus.Completed;
                return true;
            }
        }

        public int CleanupApplyCount(string step)
        {
            lock (gate) return cleanupApplyCounts.GetValueOrDefault(step);
        }

        private bool Transition(string authenticatedUserId, Guid requestId, DeletionStatus expected, DeletionStatus next)
        {
            lock (gate)
            {
                var request = FindOwned(authenticatedUserId, requestId);
                if (request?.Status != expected) return false;
                request.Status = next;
                return true;
            }
        }

        private DeletionRequest? FindOwned(string authenticatedUserId, Guid requestId)
            => requests.FirstOrDefault(x => x.Id == requestId && x.UserId == authenticatedUserId);

        private static string Hash(string value)
            => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(value)));

        private static bool FixedTimeEquals(string left, string right)
            => CryptographicOperations.FixedTimeEquals(Convert.FromHexString(left), Convert.FromHexString(right));
    }
}
