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
Completed at UTC: 2026-12-29T16:33:00Z
Elapsed time: 18m 0s
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red regression proof on real PostgreSQL before the fix; the NoOp anti-cheat double in practice tests was replaced for the new coverage; no test was weakened.
Owner/hypothesis: Practice answers return 409 on PostgreSQL because AnswerPatternAntiCheatService.LoadHistoryAsync runs three queries on one ApiDbContext through Task.WhenAll, and MapError maps every InvalidOperationException to CONFLICT. Falsifier: a PostgreSQL run with the real anti-cheat service must reproduce the 409 before the fix.
Files inspected: 16
Files changed: 10
Searches: 9
Validation runs: 9
Failed retries: 0

## Outcome
- Branch claude/practice-409-p0 (from 9acc4cf, local only, not pushed). Practice start, answer, next question and complete work on PostgreSQL with the real anti-cheat service; replay returns the settled result; a real conflict still returns 409; unexpected failures return 500 INTERNAL_ERROR with a safe message.

## Red proof (before any product change)
- New PostgreSQL tests: 4 of 4 failed.
- Shared service: InvalidOperationException "A second operation was started on this context instance..." at LoadHistoryAsync (Task.WhenAll, line 580).
- HTTP start then answer: 409 Conflict where 200 OK is expected.

## Changed paths
- src/MathLearning.Infrastructure/Services/AntiCheat/AnswerPatternAntiCheatService.cs (three history queries awaited in order; same results and order)
- src/MathLearning.Api/Services/PracticeSessionConflictException.cs (new; the only practice error that maps to 409)
- src/MathLearning.Api/Services/PracticeSessionService.cs (five known state conflicts throw the typed exception; replay-payload failures stay unexpected)
- src/MathLearning.Api/Endpoints/PracticeSessionEndpoints.cs (MapError internal; typed conflict to CONFLICT; other failures logged and returned as INTERNAL_ERROR 500)
- src/MathLearning.Api/Services/PracticeAnalyticsUpdater.cs (sets AttemptKey on the practice QuizAttempt)
- src/MathLearning.Application/Services/IPracticeAnalyticsUpdater.cs (AttemptKey on PracticeAttemptAnalyticsInput)
- tests/MathLearning.Tests/Endpoints/PracticeSessionAntiCheatPostgresTests.cs (new; HTTP start, answer, next, complete; replay; real conflict 409)
- tests/MathLearning.Tests/Endpoints/PracticeSessionErrorMappingTests.cs (new; MapError mapping)
- tests/MathLearning.Tests/Idempotency/AnswerPatternAntiCheatHistoryPostgresTests.cs (new; adaptive and sync sources on the shared service)
- tests/MathLearning.Tests/Idempotency/PracticeSessionIdempotencyTests.cs (typed conflict expectation; real-anti-cheat service-level second answer test)

## Root causes found
- Bug 1: Task.WhenAll over three queries on one DbContext (Npgsql rejects it); MapError turned it into 409.
- Bug 2 (found by the regression test after bug 1 was fixed): PracticeAnalyticsUpdater inserted a QuizAttempt with the default empty AttemptKey. The column has a unique index, so the second answer in any session failed with 23505 duplicate key, which surfaced as a 500.

## Validation
Validation run: Focused red run before fix: 4 failed (shared-service InvalidOperationException; HTTP 409 on first answer). | Focused after fix 1: 27 passed, 1 failed (second answer 500). | Diagnostic service-level run: 23505 on UX_quiz_attempt_attempt_key at SaveChanges. | Focused after fix 2: 29 passed, 0 failed. | Full MathLearning.Tests against local PostgreSQL 16: 1442 passed, 14 skipped, 0 failed, exit 0 (total 1456). | dotnet format --verify-no-changes: 0 findings in the 10 touched files; 309 findings remain in untouched files and are unchanged.
Validation not run: adaptive and sync endpoints end to end (covered at shared-service level only); CI (not pushed); main; deploy; migration (none, no schema change); Flutter client.

## Exceptions and learning
Mistakes observed: none
Waste: the existing practice tests used NoOpAnswerPatternAntiCheatService, which hid bug 1 and bug 2. The new coverage uses the real service. The first diagnostic run logged only a 500, so the second-answer test was added at service level to show the exception.
Missed: Budget medium exceeded: changed 10>6 (4 new files for the regression and mapping proof).
Follow-up: SyncService.UpdateAnalyticsProjectionAsync inserts a QuizAttempt with an empty AttemptKey on every synced answer. The same unique-index collision is expected on the second synced answer on PostgreSQL. Not proven by a test and not changed in this run; needs a sync PostgreSQL test and a per-device key.
Residual risk: Practice answers still reveal the correct option id on settled attempts (unchanged). Unexpected practice failures now return 500, so any future unhandled domain conflict will surface as a server error rather than 409.
Documentation impact: no durable doc lists practice error mappings; docs/mobile_api_contract.md and API_ENDPOINT_INVENTORY.md have no practice CONFLICT or 500 entries to update. No route or contract change.
Cross-repo impact: none. The mobile client sees 500 INTERNAL_ERROR, not 409, for unexpected practice failures; success payloads are unchanged.

## Delivery
State: Needs merge
Branch/PR: claude/practice-409-p0 (local only, not pushed, no PR)
Commit SHA: self
Completion %: 75
