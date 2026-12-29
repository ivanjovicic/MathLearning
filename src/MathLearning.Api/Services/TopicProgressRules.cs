using Microsoft.Extensions.Configuration;

namespace MathLearning.Api.Services;

/// <summary>
/// Topic ids in the order pupils unlock them (<c>Progress:TopicOrder</c>). Topics that are not listed
/// follow after the listed ones, by id.
/// </summary>
public interface ITopicProgressOrder
{
    IReadOnlyList<int> PreferredTopicIds { get; }
}

public sealed class ConfiguredTopicProgressOrder : ITopicProgressOrder
{
    public ConfiguredTopicProgressOrder(IConfiguration configuration)
    {
        PreferredTopicIds = configuration.GetSection("Progress:TopicOrder").Get<int[]>() ?? [];
    }

    public IReadOnlyList<int> PreferredTopicIds { get; }
}

/// <summary>Unlock rules shared by GET /api/progress/topics and GET /api/progress/topics/{id}/subtopics.</summary>
public static class TopicProgressRules
{
    /// <summary>Accuracy (percent) on the previous playable topic that unlocks the next one.</summary>
    public const double UnlockAccuracy = 60.0;

    /// <summary>
    /// Orders items by the preferred ids first (in that order), then the rest by id. Unknown and repeated
    /// preferred ids are ignored.
    /// </summary>
    public static List<T> Order<T>(IEnumerable<T> items, Func<T, int> idOf, IReadOnlyList<int> preferredIds)
    {
        var ordered = items.OrderBy(idOf).ToList();
        var byId = ordered.ToDictionary(idOf);
        var result = new List<T>(ordered.Count);
        var placed = new HashSet<int>();

        foreach (var id in preferredIds)
        {
            if (byId.TryGetValue(id, out var item) && placed.Add(id))
            {
                result.Add(item);
            }
        }

        result.AddRange(ordered.Where(item => !placed.Contains(idOf(item))));
        return result;
    }
}
