# P09B Concurrent Duplicate Provider-Test Preparation Evidence

Evidence format: v2
Prompt ID: P09B-CONCURRENT-DUPLICATE-PROVIDER-PROOF-01
Queue: user-assigned
Agent/tool: Codex
Model provider: OpenAI
Model name/id: GPT-6
Client/IDE: Codex desktop
Run mode: tests
Token budget: medium
Started at UTC: 2026-12-15T19:18:00Z
Completed at UTC: 2026-12-15T19:27:51Z (local-only preparation; PostgreSQL execution and remote admission pending)
Elapsed time: 9m 51s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001
How this run avoids prior mistakes: separate an actual provider assertion from a gate-zero skip; use deterministic transaction-read synchronization; preserve the published PR head and wait for candidate-specific admission before remote delivery.
Owner/hypothesis: P09B offline-submit duplicate settlement. Hypothesis: no existing executed PostgreSQL proof establishes safety for two simultaneous identical `/api/quiz/offline-submit` requests; falsifier: an existing test on this exact endpoint demonstrably synchronizes and proves both requests settle once.
Files inspected: 8
Files changed: 2
Searches: 5
Validation runs: 14
Failed retries: 1

## Outcome

- Source/test inspection found no existing concurrent PostgreSQL test for `/api/quiz/offline-submit`: the new provider fixture covers sequential replay; existing P09B relational rollback/retry runs on SQLite; `QuizAnswerSettlementPostgresTests` covers the separate `/api/quiz/answer` route and sequential replay.
- Added a local-only Npgsql regression test on an isolated branch based on published PR #71 head `3ca2e1073bb9d34562376349d70194f7093d0982`. A `DbCommandInterceptor` blocks both requests at the `UserAnswers` existing-answer read after each enters the endpoint's serializable transaction; releasing after both arrive makes the no-existing-answer race deterministic without sleeps.
- The prepared assertions require both HTTP 200 responses, one imported answer and one replay, total XP 10 in each response, exactly one correct answer/audit/stat/outbox row, one progress attempt, exactly-once profile XP, and an unchanged issued-session snapshot.
- No runtime source was changed. The test remains LOCAL_ONLY; it has not executed against PostgreSQL and is not provider proof.

## Changed paths

- `tests/MathLearning.Tests/Endpoints/OfflineBatchSubmitConcurrentPostgresTests.cs`
- This evidence file.

## Validation

- `POSTGRES_PROVIDER_TESTS_REQUIRED=0 dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --filter FullyQualifiedName~OfflineBatchSubmitConcurrentPostgresTests`: restore/build succeeded; 0 passed, 0 failed, 1 explicitly skipped, 1 total. The first `--no-restore` attempt failed with `NETSDK1004` because this new worktree had no assets file; reran with restore. One xUnit analyzer warning was corrected; final `--no-restore` rerun compiled with no warning and again skipped 1/1. No PostgreSQL connection attempted.
- `git diff --check`: pass.
- `python -B scripts/validate_agent_evidence.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --verify-git`: 0 failures, 0 warnings.
- `python -B scripts/analyze_agent_runs.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --fail-on-regression`: 0 regressions; 4 v2 runs analyzed.
- `python -B scripts/validate_agent_system.py`: 0 failures.
- `python -B scripts/check_documentation_health.py --full-links`: 30 documents, 0 failures.

Validation not run: provider assertions and concurrent requests against PostgreSQL. Local PostgreSQL authentication SQLSTATE `28P01` was not retried. This branch has no remote PR update or Actions run.

## Exceptions and learning

Mistakes observed: BACKEND-MISTAKE-VALIDATION-001 repeated; prevention=do not treat provider-disabled skip as execution evidence. Initial no-restore invocation in the fresh worktree lacked `project.assets.json`; restored before rerunning.
Waste: one xUnit2031 analyzer warning; replaced filtered `Assert.Single` with its predicate overload.
Missed: deterministic barrier and full side-effect assertions are only structurally compiled; actual transaction outcome remains unverified.
Follow-up: obtain exact-head read-only review, then request separate candidate-specific admission before adding this test to PR #71. The coordinator authorized the current `3ca2e107...` delivery only; do not push this local branch. Merge remains blocked pending successful Npgsql provider run and concurrency acceptance.
Residual risk: PostgreSQL execution may expose 500/retry behavior or duplicate side effects under concurrent identical requests. If so, report the result before any runtime fix. This test is local preparation only.
Documentation impact: added this run log only; no durable product API or database docs changed.
Cross-repo impact: no mobile or content-author files changed.

## Delivery

State: Blocked
Branch/PR: local branch `codex/lane-p-p09b-concurrency-20261215` based on exact published PR #71 head `3ca2e1073bb9d34562376349d70194f7093d0982`; local-only, no remote update or Actions dispatch.
Commit SHA: self
Completion %: 79
Additional paid Actions expenditure: USD 0
