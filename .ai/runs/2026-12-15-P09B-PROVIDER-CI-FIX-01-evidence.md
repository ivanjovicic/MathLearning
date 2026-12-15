# P09B Provider CI Assertion Correction Evidence

Evidence format: v2
Prompt ID: P09B-PROVIDER-CI-FIX-01
Queue: user-assigned
Agent/tool: Codex
Model provider: OpenAI
Model name/id: GPT-6
Client/IDE: Codex desktop
Run mode: known-fix
Token budget: low
Started at UTC: 2026-12-15T19:03:54Z
Completed at UTC: 2026-12-15T19:12:55Z (local correction; exact-head review and remote delivery pending)
Elapsed time: 9m 01s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001
How this run avoids prior mistakes: record the exact hosted failure and distinguish executed PostgreSQL assertions from the later assertion failure; keep runtime unchanged and require review/authorization for the new SHA.
Owner/hypothesis: P09B provider-test fixture. Hypothesis: the only CI failure is an unsupported expectation that the transaction-scoped XP award writes `UserXpEvent`; falsifier: current `AddXpWithinTransactionAsync` or existing P09B relational proof requires that event as part of its settlement contract.
Files inspected: 4
Files changed: 2
Searches: 1
Validation runs: 18
Failed retries: 1

## Outcome

- Database Validation run `49621333085` on prior exact head `9de436c285a2025a8f203e06f41cff5e5af5172a` built successfully, passed schema-from-zero 7/7, and ran the full suite: 1393 passed, 1 failed, 0 skipped, 1394 total.
- The new test executed against `Npgsql.EntityFrameworkCore.PostgreSQL`; logs show provider and injected-rollback assertion markers. The answer, audit, stats and profile checks passed before the fixture failed on `UserXpEvents` count (expected 1, actual 0). The test stopped before replay and rejected-session assertions.
- Source inspection confirms `QuizEndpoints` uses `XpTrackingService.AddXpWithinTransactionAsync`, which updates the profile and progress/reward state but does not add a `UserXpEvent`. The existing SQLite P09B test asserts exactly-once profile XP and does not require an event row. Removed the unsupported event-count assertion; no product/runtime code changed.

## Changed paths

- `tests/MathLearning.Tests/Endpoints/OfflineBatchSubmitPostgresTests.cs`
- This evidence file.

## Validation

- Exact prior-head GitHub Actions run `49621333085`: build pass; schema-from-zero 7/7; full suite 1393/1394 with the one fixture assertion failure above; provider setup and rollback assertions actually executed; no successful full provider test yet.
- Corrected local focused command: `POSTGRES_PROVIDER_TESTS_REQUIRED=0 dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --no-restore --filter FullyQualifiedName~OfflineBatchSubmitPostgresTests` — build passed, 0 passed, 0 failed, 1 explicitly skipped, 1 total, exit 0. No PostgreSQL connection attempted.
- `git diff --check`: pass.
- `python -B scripts/validate_agent_evidence.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --verify-git`: initial run reported 2 schema findings (noncanonical blocked-state text and missing mistake ID); corrected both. Final recheck on `8ca6aa7b878080f53b6c7580eb1b0fe12e1c95fb`: 0 failures, 0 warnings.
- `python -B scripts/analyze_agent_runs.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --fail-on-regression`: 0 regressions.
- `python -B scripts/validate_agent_system.py`: 0 failures.
- `python -B scripts/check_documentation_health.py --full-links`: 30 documents, 0 failures.

Validation not run: Corrected-candidate PostgreSQL assertions. Provider assertions await exact-head independent review, coordinator admission and normal Database Validation. Prior local PostgreSQL authentication failure SQLSTATE `28P01` was not retried.

## Exceptions and learning

Mistakes observed: BACKEND-MISTAKE-VALIDATION-001 repeated; prevention=require exact provider assertions to complete before claiming provider proof. The fixture also assumed the transaction XP path creates an XP event; Npgsql CI falsified that assumption. Settlement is asserted through answer/audit/stat/profile/outbox records instead.
Waste: the first evidence validation rejected noncanonical State and mistake text; corrected to the accepted evidence schema.
Missed: the initial hosted candidate did not reach replay or invalid-session assertions because the unsupported XP-event assertion stopped execution.
Follow-up: commit the bounded test/evidence correction, obtain exact-head independent review, then request fresh candidate-specific coordinator authorization before updating PR #71. Keep merge blocked until the corrected PostgreSQL assertions pass and the owner decides whether simultaneous duplicate-request coverage is required.
Residual risk: no complete passing PostgreSQL execution exists yet. The existing full-suite count includes the failing test and does not establish the new fixture's complete provider acceptance. Simultaneous duplicate-request race remains open; prior 26/26 proof uses unchanged focused tests and SQLite.
Documentation impact: added this run log only; no API contract or runtime owner changed.
Cross-repo impact: mobile repository remains read-only; no mobile or content-author files changed.

## Delivery

State: Blocked
Branch/PR: local successor to remote Draft PR #71 at failed head `9de436c285a2025a8f203e06f41cff5e5af5172a`; no new remote update or Actions dispatch.
Commit SHA: self
Completion %: 79
Additional paid Actions expenditure: USD 0
