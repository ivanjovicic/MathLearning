using MathLearning.Domain.Entities;

namespace MathLearning.Tests.Domain;

public sealed class QuizSessionIssuedOptionOrderTests
{
    private const int QuestionId = 41;
    private const int CorrectOptionId = 411;
    private static readonly int[] OptionIds = [411, 412, 413, 414];

    [Fact]
    public void Plan_HoldsEveryOptionIdExactlyOnce()
    {
        var plan = QuizSession.PlanIssuedOptionOrder([CreateQuestion()], new Random(1));

        Assert.Equal(OptionIds, plan[QuestionId].Order().ToArray());
    }

    [Fact]
    public void Plan_IsReproduciblePerSeed_AndVariesAcrossSessions()
    {
        var question = CreateQuestion();

        var first = QuizSession.PlanIssuedOptionOrder([question], new Random(7))[QuestionId];
        var again = QuizSession.PlanIssuedOptionOrder([question], new Random(7))[QuestionId];
        Assert.Equal(first, again);

        var distinctOrders = Enumerable.Range(1, 20)
            .Select(seed => string.Join(",", QuizSession.PlanIssuedOptionOrder([question], new Random(seed))[QuestionId]))
            .Distinct()
            .Count();
        Assert.True(distinctOrders > 1, "Twenty seeds produced one option order.");
    }

    [Fact]
    public void Plan_MovesTheCorrectOptionAwayFromFixedPositions()
    {
        var question = CreateQuestion();

        var correctPositions = Enumerable.Range(1, 40)
            .Select(seed => Array.IndexOf(
                QuizSession.PlanIssuedOptionOrder([question], new Random(seed))[QuestionId],
                CorrectOptionId))
            .ToHashSet();

        Assert.True(correctPositions.Count > 1, "The correct option never changed position.");
    }

    [Fact]
    public void SetIssuedQuestions_StoresThePlannedOrder_AndNumbersOptionsByDisplayPosition()
    {
        var question = CreateQuestion();
        var plan = QuizSession.PlanIssuedOptionOrder([question], new Random(3));
        var session = NewSession();

        session.SetIssuedQuestions([question], issuedOptionOrders: plan);

        var snapshot = session.GetIssuedQuestionSnapshot(QuestionId)!;
        Assert.Equal(plan[QuestionId], snapshot.Options.Select(o => o.Id).ToArray());
        Assert.Equal(new[] { 0, 1, 2, 3 }, snapshot.Options.Select(o => o.Order).ToArray());
        Assert.Equal(CorrectOptionId, snapshot.CorrectOptionId);
        Assert.Single(snapshot.Options, o => o.IsCorrect);
    }

    [Fact]
    public void StoredOrder_SurvivesTheStoredJson_AndApplyToRestoresIt()
    {
        var question = CreateQuestion();
        var plan = QuizSession.PlanIssuedOptionOrder([question], new Random(5));
        var session = NewSession();
        session.SetIssuedQuestions([question], issuedOptionOrders: plan);

        var reloaded = new QuizSession
        {
            Id = session.Id,
            UserId = session.UserId,
            StartedAt = session.StartedAt,
            IssuedQuestionIdsJson = session.IssuedQuestionIdsJson
        };
        var snapshot = reloaded.GetIssuedQuestionSnapshot(QuestionId)!;
        Assert.Equal(plan[QuestionId], snapshot.Options.Select(o => o.Id).ToArray());

        var liveCopy = CreateQuestion();
        snapshot.ApplyTo(liveCopy);
        Assert.Equal(plan[QuestionId], liveCopy.Options.OrderBy(o => o.Order).Select(o => o.Id).ToArray());
    }

    [Fact]
    public void WithoutAPlan_TheStoredOrderIsTheQuestionsOwnOrder()
    {
        var question = CreateQuestion();
        var session = NewSession();

        session.SetIssuedQuestions([question]);

        var snapshot = session.GetIssuedQuestionSnapshot(QuestionId)!;
        Assert.Equal(OptionIds, snapshot.Options.Select(o => o.Id).ToArray());
        Assert.Equal(new[] { 1, 2, 3, 4 }, snapshot.Options.Select(o => o.Order).ToArray());
    }

    [Fact]
    public void QuestionWithoutOptions_PlansAnEmptySequence_AndIssuesNoOptionId()
    {
        var question = CreateQuestion(id: 29, optionIds: [], correctOptionId: null);
        var plan = QuizSession.PlanIssuedOptionOrder([question], new Random(2));
        Assert.Empty(plan[29]);

        var session = NewSession();
        session.SetIssuedQuestions([question], issuedOptionOrders: plan);

        var snapshot = session.GetIssuedQuestionSnapshot(29)!;
        Assert.Empty(snapshot.Options);
        Assert.Null(snapshot.CorrectOptionId);
    }

    private static QuizSession NewSession() => new()
    {
        Id = Guid.NewGuid(),
        UserId = "order-owner",
        StartedAt = DateTime.UtcNow
    };

    // Options are inserted correct-first (order 1), the layout the current catalogue uses.
    private static Question CreateQuestion(
        int id = QuestionId,
        int[]? optionIds = null,
        int? correctOptionId = CorrectOptionId)
    {
        optionIds ??= OptionIds;

        var question = new Question($"Question {id}?", 1, 1);
        typeof(Question).GetProperty(nameof(Question.Id))!
            .GetSetMethod(nonPublic: true)!
            .Invoke(question, new object[] { id });

        var options = optionIds
            .Select((optionId, index) =>
            {
                var option = new QuestionOption($"Option {optionId}", optionId == correctOptionId, index + 1);
                option.AssignPersistentId(optionId);
                return option;
            })
            .ToList();
        question.ReplaceOptions(options);

        if (correctOptionId is int correct)
        {
            question.SetCorrectOptionId(correct);
        }

        return question;
    }
}
