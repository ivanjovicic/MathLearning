# PRACTICE-ANSWER-409-P0 Evidence

Evidence format: v2
Prompt ID: PRACTICE-ANSWER-409-P0-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T16:15:00Z
Completed at UTC: 2026-12-29T16:54:00Z
Elapsed time: 39m 0s
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red regression proof on real PostgreSQL before each fix; the NoOp anti-cheat double in practice tests was replaced for the new coverage; no test was weakened.
Owner/hypothesis: Practice answers return 409 on PostgreSQL because AnswerPatternAntiCheatService.LoadHistoryAsync runs three queries on one ApiDbContext through Task.WhenAll, and MapError maps every InvalidOperationException to CONFLICT. Falsifier: a PostgreSQL run with the real anti-cheat service must reproduce the 409 before the fix.
Files inspected: 22
Files changed: 14
Searches: 15
Validation runs: 18
Failed retries: 1

## Outcome
- Candidate on claude/practice-409-p0 (base main 9acc4cf): practice start, answer, next question and complete work on PostgreSQL with the real anti-cheat service; three answers then complete work over HTTP; two learners interleave on one database; replay returns the settled result with no extra XP; a real conflict returns 409; unexpected failures return 500 INTERNAL_ERROR with a safe message; SyncService accepts two offline answers.

## Red proof (before each product change)
- Round 1: 4 of 4 new PostgreSQL tests failed. Shared service: InvalidOperationException "A second operation was started on this context instance..." at LoadHistoryAsync (Task.WhenAll). HTTP start then answer: 409 Conflict where 200 OK is expected.
- Round 1, after the anti-cheat fix: second answer returned 500. Service-level repro: 23505 duplicate key on UX_quiz_attempt_attempt_key at SaveChanges.
- Round 2: SyncService two-offline-answers test failed with 23505 on UX_quiz_attempt_attempt_key on the second synced answer.

## Changed paths
- src/MathLearning.Infrastructure/Services/AntiCheat/AnswerPatternAntiCheatService.cs (three history queries awaited in order; same results and order)
- src/MathLearning.Application/Helpers/QuizAttemptKey.cs (new; one builder for the attempt key, ingest format, SHA-256 user fallback above 160 characters)
- src/MathLearning.Api/Services/PracticeSessionConflictException.cs (new; the only practice error that maps to 409)
- src/MathLearning.Api/Services/PracticeSessionService.cs (five known state conflicts throw the typed exception; practice attempt key built with QuizAttemptKey)
- src/MathLearning.Api/Endpoints/PracticeSessionEndpoints.cs (MapError internal; typed conflict to CONFLICT; other failures logged and returned as INTERNAL_ERROR 500)
- src/MathLearning.Api/Services/PracticeAnalyticsUpdater.cs (sets AttemptKey on the practice QuizAttempt from the input)
- src/MathLearning.Application/Services/IPracticeAnalyticsUpdater.cs (AttemptKey on PracticeAttemptAnalyticsInput)
- src/MathLearning.Infrastructure/Services/Sync/SyncService.cs (UpdateAnalyticsProjectionAsync sets AttemptKey with source "sync")
- tests/MathLearning.Tests/Endpoints/PracticeSessionAntiCheatPostgresTests.cs (new; three answers then complete; two interleaved learners; replay with no extra XP; real conflict 409)
- tests/MathLearning.Tests/Endpoints/PracticeSessionErrorMappingTests.cs (new; MapError mapping)
- tests/MathLearning.Tests/Idempotency/AnswerPatternAntiCheatHistoryPostgresTests.cs (new; adaptive and sync sources on the shared service)
- tests/MathLearning.Tests/Services/SyncOfflineAnswersPostgresTests.cs (new; two signed offline answers through SyncAsync on PostgreSQL)
- tests/MathLearning.Tests/Idempotency/PracticeSessionIdempotencyTests.cs (typed conflict expectation; real-anti-cheat service-level second answer test)
- tests/MathLearning.Tests/Idempotency/AdaptiveSessionAnswerIdempotencyTests.cs (reused from 99cd730 unchanged: adaptive service uses the real anti-cheat service)

## Root causes found
- Bug 1: Task.WhenAll over three queries on one DbContext (Npgsql rejects it); MapError turned it into 409.
- Bug 2: PracticeAnalyticsUpdater inserted a QuizAttempt with the default empty AttemptKey. The column is required and has a table-wide unique index, so the second practice answer failed with 23505, surfaced as 500.
- Bug 3: SyncService.UpdateAnalyticsProjectionAsync had the same empty key. The second synced answer failed with 23505. Found by the round-2 red test.

## Validation
Validation run: Round 1 red: 4 failed. | Round 1 after fix: 27 passed, 1 failed (second answer 500). | Round 1 diagnostic: 23505 on UX_quiz_attempt_attempt_key. | Round 1 after attempt-key fix: 29 passed, 0 failed. | Round 2 red (sync): 1 failed, 23505 on the second synced answer. | Round 2 focused after fix (practice, anti-cheat, sync): 31 passed, 0 failed. | Full MathLearning.Tests on local PostgreSQL 16: 1444 passed, 14 skipped, 0 failed, exit 0 (total 1458). | dotnet format --verify-no-changes: 0 findings in touched files. | git fsck --no-dangling: clean. | Adaptive suite with the real anti-cheat service and the PostgreSQL variant enabled (POSTGRES_PROVIDER_TESTS_REQUIRED=1): 5 passed, 0 failed. | dotnet format --verify-no-changes on the reused adaptive file: clean.
Validation not run: CI (not run; push only to a preserve/ branch); main; deploy; migration (none, no schema change); Flutter client. 99cd730 was compared, not merged: its three-query fix matches this candidate, and its PracticeAnswerAntiCheatPostgresTests is not included.

## Exceptions and learning
Mistakes observed: none
Waste: the existing practice and sync tests used NoOp anti-cheat, which hid bugs 1 and 2 and 3. The new coverage uses the real service. The local PostgreSQL cluster had stopped between runs; the first sync red run failed with connection refused and was rerun after a restart (environment, not product).
Missed: Budget medium exceeded: changed 13>6, searches 13>4. Completion capped at 75.
Follow-up: 99cd730 (preserve/server-p0-409-99cd730) does not set AttemptKey in PracticeAnalyticsUpdater or SyncService, so by inspection it should fail on a second answer on PostgreSQL (not run here). This candidate includes that fix. The owner decides which branch to keep.
Residual risk: practice and sync answers still reveal the correct option id on settled attempts (unchanged). Unexpected failures now return 500, so an unhandled domain conflict surfaces as a server error. Sync replays of the same operation rely on upstream sync-log idempotency; the attempt key does not dedupe them.
Documentation impact: no durable doc lists practice or sync error mappings; no route or contract change.
Cross-repo impact: none for success payloads. The mobile client sees 500 INTERNAL_ERROR, not 409, for unexpected practice failures.

## Delivery
State: Needs merge
Branch/PR: preserve/server-practice-1c260fe-<new sha> (pushed on request; no PR; not merged; no deploy)
Commit SHA: self
Completion %: 75
