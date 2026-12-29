using MathLearning.Api.Endpoints;
using MathLearning.Api.Services;
using Microsoft.Extensions.Logging.Abstractions;

namespace MathLearning.Tests.Endpoints;

public sealed class PracticeSessionErrorMappingTests
{
    [Fact]
    public void KnownPracticeConflict_MapsToConflictCode()
    {
        var result = PracticeSessionEndpoints.MapError<object>(
            new PracticeSessionConflictException("Practice session is not active."),
            NullLogger.Instance);

        Assert.False(result.Success);
        Assert.Equal("CONFLICT", result.ErrorCode);
        Assert.Equal("Practice session is not active.", result.Error);
    }

    [Fact]
    public void UnexpectedInvalidOperation_IsNotAConflict_AndReturnsSafeInternalError()
    {
        var result = PracticeSessionEndpoints.MapError<object>(
            new InvalidOperationException("A second operation was started on this context instance."),
            NullLogger.Instance);

        Assert.False(result.Success);
        Assert.Equal("INTERNAL_ERROR", result.ErrorCode);
        Assert.Equal("Practice session request failed.", result.Error);
    }

    [Fact]
    public void ExistingValidationAndNotFoundMappings_AreUnchanged()
    {
        var validation = PracticeSessionEndpoints.MapError<object>(new ArgumentException("bad"), NullLogger.Instance);
        var notFound = PracticeSessionEndpoints.MapError<object>(new KeyNotFoundException("missing"), NullLogger.Instance);

        Assert.Equal("VALIDATION_ERROR", validation.ErrorCode);
        Assert.Equal("NOT_FOUND", notFound.ErrorCode);
    }
}
