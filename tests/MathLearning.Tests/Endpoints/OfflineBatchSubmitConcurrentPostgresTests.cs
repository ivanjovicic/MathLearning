using System.Data.Common;
using System.Collections.Concurrent;
using System.Net;
using System.Text;
using System.Text.Json;
using MathLearning.Api;
using MathLearning.Domain.Entities;
using MathLearning.Infrastructure.Persistance;
using MathLearning.Tests.Helpers;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Npgsql;
using Xunit.Abstractions;

namespace MathLearning.Tests.Endpoints;

public sealed class OfflineBatchSubmitConcurrentPostgresTests(ITestOutputHelper output)
{
    [PostgresProviderFact]
    [Trait("Category", "PostgresProvider")]
    public async Task OfflineSubmit_ConcurrentIdenticalRequests_SettleExactlyOnce()
    {
        var userId = NewUserId();
        var barrier = new UserAnswerReadBarrier(userId);
        var diagnostics = new ProviderDiagnosticCapture();
        var database = await PostgresTestDatabase.CreateAsync();
        await using var factory = new ConcurrentPostgresWebApplicationFactory(database, barrier, diagnostics);
        using var client = factory.CreateClient();

        using (var providerScope = factory.Services.CreateScope())
        {
            var db = providerScope.ServiceProvider.GetRequiredService<ApiDbContext>();
            Assert.Equal("Npgsql.EntityFrameworkCore.PostgreSQL", db.Database.ProviderName);
            Assert.True(await db.Database.CanConnectAsync());
            output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: api_provider=Npgsql.EntityFrameworkCore.PostgreSQL; endpoint=/api/quiz/offline-submit; case=concurrent-identical-request");
        }

        await EnsureUserAsync(factory, userId);
        var sessionId = await CreateIssuedSessionAsync(factory, userId, questionId: 1);
        var issuedCorrectOptionId = await ReadIssuedCorrectOptionIdAsync(factory, sessionId, questionId: 1);
        var beforeSession = await ReadSessionSnapshotAsync(factory, sessionId);
        var answeredAt = DateTime.UtcNow.AddMinutes(-5);
        var payload = BuildPayload(sessionId, issuedCorrectOptionId, answeredAt);

        diagnostics.Reset();
        var firstRequest = PostAsUserAsync(client, userId, payload);
        var secondRequest = PostAsUserAsync(client, userId, payload);
        var responses = await Task.WhenAll(firstRequest, secondRequest)
            .WaitAsync(TimeSpan.FromSeconds(60));

        try
        {
            var responseTexts = await Task.WhenAll(responses.Select(response => response.Content.ReadAsStringAsync()));
            for (var index = 0; index < responses.Length; index++)
            {
                output.WriteLine(
                    $"HTTP_RESPONSE index={index + 1} status={(int)responses[index].StatusCode} " +
                    $"contentType={responses[index].Content.Headers.ContentType?.MediaType ?? "unknown"} " +
                    $"bodySummary={SummarizeResponseBody(responseTexts[index])}");
            }

            output.WriteLine(diagnostics.Summary());
            foreach (var diagnostic in diagnostics.Entries)
                output.WriteLine($"P09B_SAFE_DIAGNOSTIC {diagnostic}");

            Assert.True(
                barrier.MatchingReadCount >= 2,
                "Both serializable requests must reach the existing-answer read before either continues. " + diagnostics.Summary());
            Assert.True(
                responses.All(response => response.StatusCode == HttpStatusCode.OK),
                "Both identical requests must receive success. " +
                string.Join(" | ", responses.Select((response, index) =>
                    $"index={index + 1};status={(int)response.StatusCode};body={SummarizeResponseBody(responseTexts[index])}")) +
                $"; {diagnostics.Summary()}");

            var responseBodies = responseTexts
                .Select(body => JsonDocument.Parse(body).RootElement.Clone())
                .ToArray();
            var importedCounts = responseBodies.Select(body => body.GetProperty("importedCount").GetInt32()).ToArray();
            Assert.Equal(1, importedCounts.Sum());
            Assert.Contains(0, importedCounts);
            Assert.Contains(1, importedCounts);
            Assert.All(responseBodies, body => Assert.Equal(10, body.GetProperty("newXp").GetInt32()));
            output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: two identical requests overlapped at the no-existing-answer read and returned one import plus one replay");

            await AssertSettledOnceAsync(factory, userId, issuedCorrectOptionId);
            Assert.Equal(beforeSession, await ReadSessionSnapshotAsync(factory, sessionId));
            output.WriteLine("PROVIDER_ASSERTIONS_EXECUTED: concurrent settlement created one answer, audit, progress/XP update and outbox effect; issued session stayed unchanged");
        }
        finally
        {
            foreach (var response in responses)
                response.Dispose();
        }
    }

    private static string NewUserId() => $"offline-concurrent-postgres-{Guid.NewGuid():N}";

    private static object BuildPayload(string sessionId, int correctOptionId, DateTime answeredAt)
        => new
        {
            sessionId,
            answers = new[]
            {
                new
                {
                    questionId = 1,
                    answer = correctOptionId.ToString(),
                    timeSpent = 5,
                    isCorrectOffline = true,
                    answeredAt = answeredAt.ToString("O")
                }
            }
        };

    private static async Task EnsureUserAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var userManager = scope.ServiceProvider.GetRequiredService<UserManager<IdentityUser>>();
        var createResult = await userManager.CreateAsync(new IdentityUser
        {
            Id = userId,
            UserName = userId,
            Email = $"{userId}@example.test"
        });
        Assert.True(createResult.Succeeded, string.Join(", ", createResult.Errors.Select(error => error.Description)));

        db.UserProfiles.Add(new UserProfile
        {
            UserId = userId,
            Username = userId,
            DisplayName = userId,
            Coins = 0,
            Xp = 0,
            DailyXp = 0,
            WeeklyXp = 0,
            MonthlyXp = 0,
            Level = 1,
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        });
        await db.SaveChangesAsync();
    }

    private static async Task<string> CreateIssuedSessionAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var question = await db.Questions
            .Include(item => item.Options)
            .Include(item => item.Steps)
            .SingleAsync(item => item.Id == questionId);
        if (question.CurrentVersionNumber <= 0)
            question.SetCurrentVersionNumber(1);

        var session = new QuizSession
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            StartedAt = DateTime.UtcNow
        };
        session.SetIssuedQuestions([question]);
        db.QuizSessions.Add(session);
        await db.SaveChangesAsync();
        return session.Id.ToString();
    }

    private static async Task<int> ReadIssuedCorrectOptionIdAsync(
        PostgresWebApplicationFactory<Program> factory,
        string sessionId,
        int questionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var session = await db.QuizSessions.SingleAsync(item => item.Id == Guid.Parse(sessionId));
        Assert.True(session.HasIssuedQuestion(questionId));
        var snapshot = Assert.IsType<IssuedQuestionContentSnapshot>(session.GetIssuedQuestionSnapshot(questionId));
        Assert.True(snapshot.VersionNumber > 0);
        var correctOptionId = Assert.Single(snapshot.Options, option => option.IsCorrect).Id;
        Assert.True(correctOptionId > 0);
        return correctOptionId;
    }

    private static async Task<SessionSnapshot> ReadSessionSnapshotAsync(
        PostgresWebApplicationFactory<Program> factory,
        string sessionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        return await db.QuizSessions.AsNoTracking()
            .Where(session => session.Id == Guid.Parse(sessionId))
            .Select(session => new SessionSnapshot(
                session.Id,
                session.UserId,
                session.IssuedQuestionIdsJson,
                session.StartedAt))
            .SingleAsync();
    }

    private static async Task<HttpResponseMessage> PostAsUserAsync(
        HttpClient client,
        string userId,
        object payload)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/quiz/offline-submit")
        {
            Content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json")
        };
        request.Headers.Add("X-Test-UserId", userId);
        return await client.SendAsync(request);
    }

    private static string SummarizeResponseBody(string responseBody)
    {
        try
        {
            using var json = JsonDocument.Parse(responseBody);
            if (json.RootElement.ValueKind != JsonValueKind.Object)
                return $"jsonKind={json.RootElement.ValueKind};bytes={Encoding.UTF8.GetByteCount(responseBody)}";

            var summary = new List<string>();
            if (json.RootElement.TryGetProperty("errorCode", out var errorCode) &&
                errorCode.ValueKind == JsonValueKind.String &&
                IsSafeIdentifier(errorCode.GetString()))
            {
                summary.Add($"errorCode={errorCode.GetString()}");
            }

            if (json.RootElement.TryGetProperty("status", out var status) &&
                status.ValueKind == JsonValueKind.Number && status.TryGetInt32(out var statusCode))
            {
                summary.Add($"problemStatus={statusCode}");
            }

            if (json.RootElement.TryGetProperty("importedCount", out var importedCount) &&
                importedCount.ValueKind == JsonValueKind.Number && importedCount.TryGetInt32(out var imported))
            {
                summary.Add($"importedCount={imported}");
            }

            if (json.RootElement.TryGetProperty("newXp", out var newXp) &&
                newXp.ValueKind == JsonValueKind.Number && newXp.TryGetInt32(out var xp))
            {
                summary.Add($"newXp={xp}");
            }

            return $"{(summary.Count == 0 ? "allowlistedFields=none" : string.Join(';', summary))};bytes={Encoding.UTF8.GetByteCount(responseBody)}";
        }
        catch (JsonException)
        {
            return $"body=redacted;bytes={Encoding.UTF8.GetByteCount(responseBody)}";
        }
    }

    private static bool IsSafeIdentifier(string? value)
        => !string.IsNullOrWhiteSpace(value) && value.Length <= 64 &&
           value.All(character => char.IsAsciiLetterOrDigit(character) || character is '_' or '-' or '.');

    private static async Task AssertSettledOnceAsync(
        PostgresWebApplicationFactory<Program> factory,
        string userId,
        int issuedCorrectOptionId)
    {
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<ApiDbContext>();
        var answer = await db.UserAnswers.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.True(answer.IsCorrect);
        Assert.Equal(issuedCorrectOptionId.ToString(), answer.Answer);
        Assert.Equal(1, await db.UserAnswers.CountAsync(item => item.UserId == userId));
        Assert.Equal(1, await db.UserAnswerAudits.CountAsync(item => item.UserId == userId));
        Assert.Equal(1, await db.UserQuestionStats.CountAsync(item => item.UserId == userId));

        var audit = await db.UserAnswerAudits.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.Equal(10, audit.AwardedXp);
        Assert.True(audit.IsFirstTimeCorrect);

        var stat = await db.UserQuestionStats.SingleAsync(item => item.UserId == userId && item.QuestionId == 1);
        Assert.Equal(1, stat.Attempts);
        Assert.Equal(1, stat.CorrectAttempts);

        var profile = await db.UserProfiles.SingleAsync(item => item.UserId == userId);
        Assert.Equal(10, profile.Xp);
        Assert.Equal(10, profile.DailyXp);
        Assert.Equal(10, profile.WeeklyXp);
        Assert.Equal(10, profile.MonthlyXp);
        Assert.Equal(1, profile.Level);

        var outboxPayloads = await db.Outbox.AsNoTracking()
            .Select(message => message.PayloadJson)
            .ToListAsync();
        Assert.Single(outboxPayloads, payload => payload.Contains(userId, StringComparison.Ordinal));
    }

    private sealed class ConcurrentPostgresWebApplicationFactory(
        PostgresTestDatabase database,
        UserAnswerReadBarrier barrier,
        ProviderDiagnosticCapture diagnostics)
        : PostgresWebApplicationFactory<Program>(database)
    {
        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            base.ConfigureWebHost(builder);
            builder.ConfigureLogging(logging => logging.AddProvider(new RetryDiagnosticLoggerProvider(diagnostics)));
        }

        protected override void ConfigureApiDb(DbContextOptionsBuilder options)
            => options.AddInterceptors(
                new UserAnswerReadBarrierInterceptor(barrier, diagnostics),
                new TransactionLifecycleInterceptor(diagnostics));
    }

    private sealed class UserAnswerReadBarrier(string userId)
    {
        private readonly TaskCompletionSource<bool> bothRequestsArrived =
            new(TaskCreationOptions.RunContinuationsAsynchronously);
        private int matchingReadCount;

        public int MatchingReadCount => Volatile.Read(ref matchingReadCount);

        public async Task ArriveAndWaitAsync(CancellationToken cancellationToken)
        {
            if (Interlocked.Increment(ref matchingReadCount) == 2)
                bothRequestsArrived.TrySetResult(true);

            await bothRequestsArrived.Task.WaitAsync(TimeSpan.FromSeconds(30), cancellationToken);
        }

        public bool Matches(DbCommand command)
            => command.CommandText.Contains("\"UserAnswers\"", StringComparison.Ordinal) &&
               command.Parameters.Cast<DbParameter>().Any(parameter =>
                   parameter.Value is string value && string.Equals(value, userId, StringComparison.Ordinal));
    }

    private sealed class UserAnswerReadBarrierInterceptor(
        UserAnswerReadBarrier barrier,
        ProviderDiagnosticCapture diagnostics) : DbCommandInterceptor
    {
        public override async ValueTask<InterceptionResult<DbDataReader>> ReaderExecutingAsync(
            DbCommand command,
            CommandEventData eventData,
            InterceptionResult<DbDataReader> result,
            CancellationToken cancellationToken = default)
        {
            if (barrier.Matches(command))
                await barrier.ArriveAndWaitAsync(cancellationToken);

            return result;
        }

        public override Task CommandFailedAsync(
            DbCommand command,
            CommandErrorEventData eventData,
            CancellationToken cancellationToken = default)
        {
            diagnostics.RecordCommandFailure(eventData.Exception, eventData.CommandSource.ToString());
            return Task.CompletedTask;
        }
    }

    private sealed class TransactionLifecycleInterceptor(ProviderDiagnosticCapture diagnostics) : DbTransactionInterceptor
    {
        public override ValueTask<DbTransaction> TransactionStartedAsync(
            DbConnection connection,
            TransactionEndEventData eventData,
            DbTransaction result,
            CancellationToken cancellationToken = default)
        {
            diagnostics.RecordTransaction("started");
            return ValueTask.FromResult(result);
        }

        public override Task TransactionCommittedAsync(
            DbTransaction transaction,
            TransactionEndEventData eventData,
            CancellationToken cancellationToken = default)
        {
            diagnostics.RecordTransaction("committed");
            return Task.CompletedTask;
        }

        public override Task TransactionRolledBackAsync(
            DbTransaction transaction,
            TransactionEndEventData eventData,
            CancellationToken cancellationToken = default)
        {
            diagnostics.RecordTransaction("rolled-back");
            return Task.CompletedTask;
        }
    }

    private sealed class ProviderDiagnosticCapture
    {
        private readonly ConcurrentQueue<string> entries = new();
        private int startedTransactions;
        private int committedTransactions;
        private int rolledBackTransactions;

        public IReadOnlyList<string> Entries => entries.ToArray();

        public void Reset()
        {
            while (entries.TryDequeue(out _)) { }
            Interlocked.Exchange(ref startedTransactions, 0);
            Interlocked.Exchange(ref committedTransactions, 0);
            Interlocked.Exchange(ref rolledBackTransactions, 0);
        }

        public void RecordCommandFailure(Exception exception, string commandSource)
            => entries.Enqueue($"dbCommandFailure source={commandSource};{SummarizeException(exception)}");

        public void RecordRetry(string? sqlState, string? constraintName, object? attempt, object? maxAttempts)
            => entries.Enqueue(
                $"transactionRetry sqlState={SafeSqlState(sqlState)} constraint={SafeConstraint(constraintName)} " +
                $"attempt={SafeInteger(attempt)}/{SafeInteger(maxAttempts)} rollbackCompleted=true");

        public void RecordEfConcurrencyRetry(object? attempt, object? maxAttempts)
            => entries.Enqueue($"transactionRetry kind=ef-concurrency attempt={SafeInteger(attempt)}/{SafeInteger(maxAttempts)} rollbackCompleted=true");

        public void RecordTransaction(string outcome)
        {
            switch (outcome)
            {
                case "started": Interlocked.Increment(ref startedTransactions); break;
                case "committed": Interlocked.Increment(ref committedTransactions); break;
                case "rolled-back": Interlocked.Increment(ref rolledBackTransactions); break;
            }
        }

        public string Summary()
            => $"transactionEvents started={Volatile.Read(ref startedTransactions)} " +
               $"committed={Volatile.Read(ref committedTransactions)} rolledBack={Volatile.Read(ref rolledBackTransactions)}";

        private static string SummarizeException(Exception exception)
        {
            var layers = new List<string>();
            string? sqlState = null;
            string? constraint = null;
            for (Exception? current = exception; current is not null; current = current.InnerException)
            {
                layers.Add(current.GetType().Name);
                if (current is PostgresException postgres)
                {
                    sqlState = postgres.SqlState;
                    constraint = postgres.ConstraintName;
                }
            }

            return $"exceptionChain={string.Join('>', layers)};sqlState={SafeSqlState(sqlState)};constraint={SafeConstraint(constraint)}";
        }

        private static string SafeSqlState(string? value)
            => value is { Length: 5 } && value.All(character => char.IsAsciiLetterOrDigit(character)) ? value : "unknown";

        private static string SafeConstraint(string? value)
            => value is { Length: > 0 and <= 128 } && value.All(character => char.IsAsciiLetterOrDigit(character) || character == '_')
                ? value
                : "unknown";

        private static string SafeInteger(object? value)
            => value is int integer && integer >= 0 ? integer.ToString(System.Globalization.CultureInfo.InvariantCulture) : "unknown";
    }

    private sealed class RetryDiagnosticLoggerProvider(ProviderDiagnosticCapture diagnostics) : ILoggerProvider
    {
        public ILogger CreateLogger(string categoryName) => new RetryDiagnosticLogger(diagnostics);

        public void Dispose() { }
    }

    private sealed class RetryDiagnosticLogger(ProviderDiagnosticCapture diagnostics) : ILogger
    {
        public IDisposable? BeginScope<TState>(TState state) where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => logLevel >= LogLevel.Warning;

        public void Log<TState>(
            LogLevel logLevel,
            EventId eventId,
            TState state,
            Exception? exception,
            Func<TState, Exception?, string> formatter)
        {
            if (state is not IEnumerable<KeyValuePair<string, object?>> values)
                return;

            var stateValues = values.ToDictionary(pair => pair.Key, pair => pair.Value, StringComparer.Ordinal);
            var template = stateValues.TryGetValue("{OriginalFormat}", out var originalFormat)
                ? originalFormat as string
                : null;
            if (template == "Retrying serializable transaction after PostgreSQL conflict. SqlState={SqlState} ConstraintName={ConstraintName} Attempt={Attempt}/{MaxAttempts}")
            {
                stateValues.TryGetValue("SqlState", out var sqlState);
                stateValues.TryGetValue("ConstraintName", out var constraintName);
                stateValues.TryGetValue("Attempt", out var attempt);
                stateValues.TryGetValue("MaxAttempts", out var maxAttempts);
                diagnostics.RecordRetry(sqlState as string, constraintName as string, attempt, maxAttempts);
            }
            else if (template == "Retrying serializable transaction after EF concurrency conflict. Attempt={Attempt}/{MaxAttempts}")
            {
                stateValues.TryGetValue("Attempt", out var attempt);
                stateValues.TryGetValue("MaxAttempts", out var maxAttempts);
                diagnostics.RecordEfConcurrencyRetry(attempt, maxAttempts);
            }
        }
    }

    private sealed record SessionSnapshot(Guid Id, string UserId, string IssuedQuestionIdsJson, DateTime StartedAt);
}
