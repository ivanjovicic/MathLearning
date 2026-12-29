using MathLearning.Api.Services;

namespace MathLearning.Tests.Helpers;

// Test double for ITopicProgressOrder. Topic ids are assigned by the database, so a test sets the
// order after its topics exist.
public sealed class MutableTopicProgressOrder : ITopicProgressOrder
{
    public IReadOnlyList<int> PreferredTopicIds { get; private set; } = [];

    public void Set(params int[] topicIds) => PreferredTopicIds = topicIds;
}
