using System.Data;
using MathLearning.Infrastructure.Persistance;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace MathLearning.Api.Endpoints;

internal static class ApiDbTransactionHelpers
{
    public static async Task<T> ExecuteWithSerializableRetryAsync<T>(
        ApiDbContext db,
        ILogger logger,
        Func<Task<T>> action,
        CancellationToken cancellationToken,
        string? uniqueViolationConstraintName = null,
        IReadOnlyCollection<string>? additionalUniqueViolationConstraintNames = null)
    {
        if (!db.Database.IsRelational())
        {
            db.ChangeTracker.Clear();
            var inMemoryResult = await action();
            await db.SaveChangesAsync(cancellationToken);
            return inMemoryResult;
        }

        const int maxAttempts = 3;

        for (var attempt = 1; attempt <= maxAttempts; attempt++)
        {
            db.ChangeTracker.Clear();
            await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, cancellationToken);
            try
            {
                var result = await action();
                await db.SaveChangesAsync(cancellationToken);
                await tx.CommitAsync(cancellationToken);
                return result;
            }
            catch (DbUpdateConcurrencyException) when (attempt < maxAttempts)
            {
                await tx.RollbackAsync(cancellationToken);
                logger.LogWarning(
                    "Retrying serializable transaction after EF concurrency conflict. Attempt={Attempt}/{MaxAttempts}",
                    attempt,
                    maxAttempts);
            }
            catch (Exception ex) when (
                attempt < maxAttempts &&
                IsRetryablePostgresFailure(
                    ex,
                    uniqueViolationConstraintName,
                    additionalUniqueViolationConstraintNames))
            {
                await tx.RollbackAsync(cancellationToken);
                var postgresException = FindPostgresException(ex)!;
                logger.LogWarning(
                    "Retrying serializable transaction after PostgreSQL conflict. SqlState={SqlState} ConstraintName={ConstraintName} Attempt={Attempt}/{MaxAttempts}",
                    postgresException.SqlState,
                    postgresException.ConstraintName,
                    attempt,
                    maxAttempts);
            }
        }

        throw new InvalidOperationException("Failed to process transaction after max retries.");
    }

    private static bool IsRetryablePostgresFailure(
        Exception exception,
        string? uniqueViolationConstraintName,
        IReadOnlyCollection<string>? additionalUniqueViolationConstraintNames)
    {
        var postgresException = FindPostgresException(exception);
        if (postgresException is null)
        {
            return false;
        }

        if (postgresException.SqlState == PostgresErrorCodes.SerializationFailure)
        {
            return true;
        }

        if (postgresException.SqlState != PostgresErrorCodes.UniqueViolation)
        {
            return false;
        }

        return (uniqueViolationConstraintName is not null &&
                string.Equals(
                    postgresException.ConstraintName,
                    uniqueViolationConstraintName,
                    StringComparison.Ordinal)) ||
               (additionalUniqueViolationConstraintNames?.Any(name =>
                    string.Equals(name, postgresException.ConstraintName, StringComparison.Ordinal)) ?? false);
    }

    private static PostgresException? FindPostgresException(Exception exception)
    {
        for (Exception? current = exception; current is not null; current = current.InnerException)
        {
            if (current is PostgresException postgresException)
            {
                return postgresException;
            }
        }

        return null;
    }
}
