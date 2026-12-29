using MathLearning.Api.Services;

namespace MathLearning.Tests.Services;

public sealed class TopicProgressRulesTests
{
    private sealed record Item(int Id, string Name);

    private static readonly Item Algebra = new(1, "algebra");
    private static readonly Item Geometry = new(2, "geometry");
    private static readonly Item Arithmetic = new(3, "arithmetic");

    [Fact]
    public void Order_WithoutConfiguredIds_KeepsIdOrder()
    {
        var ordered = Order([], Geometry, Arithmetic, Algebra);

        Assert.Equal(new[] { "algebra", "geometry", "arithmetic" }, Names(ordered));
    }

    [Fact]
    public void Order_PutsConfiguredIdsFirst_InConfiguredOrder()
    {
        var ordered = Order([3, 1, 2, 4], Algebra, Geometry, Arithmetic);

        Assert.Equal(new[] { "arithmetic", "algebra", "geometry" }, Names(ordered));
    }

    [Fact]
    public void Order_IgnoresUnknownAndRepeatedConfiguredIds()
    {
        var ordered = Order([9, 3, 3, 1], Algebra, Geometry, Arithmetic);

        Assert.Equal(new[] { "arithmetic", "algebra", "geometry" }, Names(ordered));
    }

    [Fact]
    public void Order_ListsUnconfiguredTopicsAfterConfiguredOnes_ByIdNotByInputOrder()
    {
        var fourth = new Item(4, "fourth");
        var fifth = new Item(5, "fifth");

        var ordered = Order([3, 1], fifth, Algebra, fourth, Arithmetic);

        Assert.Equal(new[] { "arithmetic", "algebra", "fourth", "fifth" }, Names(ordered));
    }

    private static List<Item> Order(IReadOnlyList<int> preferredIds, params Item[] items) =>
        TopicProgressRules.Order(items, item => item.Id, preferredIds);

    private static string[] Names(IEnumerable<Item> items) => items.Select(item => item.Name).ToArray();
}
