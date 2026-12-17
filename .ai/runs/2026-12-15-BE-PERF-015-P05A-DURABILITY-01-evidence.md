# BE-PERF-015-P05A-DURABILITY-01 Evidence

Evidence format: v2
Prompt ID: BE-PERF-015-P05A-DURABILITY-01
Queue: user-assigned
Agent/tool: unknown-not-exposed
Model provider: unknown-not-exposed
Model name/id: unknown-not-exposed
Client/IDE: unknown-not-exposed
Run mode: known-fix
Token budget: high
Started at UTC: 2026-12-15T20:36:37Z
Completed at UTC: 2026-12-15T21:11:46Z
Elapsed time: 35m 9s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001
How this run avoids prior mistakes: apply BACKEND-MISTAKE-EVIDENCE-001; apply BACKEND-MISTAKE-VALIDATION-001; apply BACKEND-MISTAKE-IDEM-001; apply BACKEND-MISTAKE-IDEM-002; apply BACKEND-MISTAKE-XREPO-001
Owner/hypothesis: Existing BE-PERF-015 owns practice completion; commit the session-keyed dispatch intent in the same transaction so a post-commit process exit cannot lose work.
Files inspected: 32
Files changed: 9
Searches: 9
Validation runs: 16
Failed retries: 7

## Outcome
- Implemented a local P05A candidate with a session-keyed outbox intent committed atomically with completion; deterministic SQLite proof passes. Exact-candidate PostgreSQL and delivery admission remain open.

## Changed paths
- docs/prompt_queues/backend_performance_followups_2026_07_03.md
- src/MathLearning.Domain/Events/PracticeSessionCompleted.cs
- src/MathLearning.Api/Services/PracticeSessionService.cs
- src/MathLearning.Api/Services/PracticeBackgroundJobs.cs
- src/MathLearning.Api/Services/PracticeSessionCompletedHandler.cs
- src/MathLearning.Api/Startup/ServiceRegistrationExtensions.cs
- tests/MathLearning.Tests/Idempotency/PracticeSessionIdempotencyTests.cs
- tests/MathLearning.Tests/Services/PracticeSessionServiceIntegrationTests.cs
- .ai/runs/2026-12-15-BE-PERF-015-P05A-DURABILITY-01-evidence.md

## Validation
Validation run: Baseline red reproducer: CompleteSessionAsync_PersistsOneSessionKeyedDispatchIntent_AndReplayDoesNotDuplicateIt failed on aa69c164 because the Outbox had no row; exit 1 as expected. | Focused SQLite idempotency selection: 8 passed, 0 failed, 0 skipped; dotnet test ... --filter FullyQualifiedName~PracticeSessionIdempotencyTests excluding provider-only concurrency cases; exit 0. | PracticeSessionServiceIntegrationTests: 5 passed, 0 failed, 0 skipped; exit 0. | Release build MathLearning.Tests.csproj with RunAnalyzers and EnforceCodeStyleInBuild: 0 warnings, 0 errors; exit 0. | Project-scoped dotnet format checks for API, tests, and Domain: exit 0 each. | Documentation full-links, Agent System and changed evidence validations: failures=0; git diff --check passed.
Validation not run: Exact-candidate PostgreSQL/concurrency/OutboxBatchProcessor proof: not run; the existing local PostgreSQL attempt on this unchanged credential set previously returned SQLSTATE 28P01, so credentials were not retried. | GitHub Actions and remote PR/main delivery: not run pending candidate-specific coordinator admission.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001. The repository's 30-minute high-budget limit was exceeded while restoring/building a fresh worktree; completion remains capped at 79%.
Waste: Default parallel test build hit MSB4166 wall timeout; subsequent serial build/test succeeded. Full-solution formatter hit guard idle timeout; project-scoped checks succeeded. Evidence validation initially hit a Windows cp1252 decode error; rerunning with PYTHONUTF8=1 exposed the missing mistake IDs, now recorded.
Missed: The local provider proof and independent exact-SHA review remain outstanding.
Follow-up: Coordinator: authorize or reject this exact local SHA for independent review, existing BE-PERF-015 route update, PostgreSQL Actions, and subsequent delivery decision.
Residual risk: The outbox/Hangfire boundary is at-least-once. Partial acceptance or crash can enqueue duplicate recomputation jobs; exact-candidate provider behavior remains unproved.
Documentation impact: Updated the existing BE-PERF-015 owner row/status; no endpoint inventory change because route and response contract remain unchanged.
Cross-repo impact: No mobile source changes. Read-only mobile beta v9 main was 828ee257eadadfde6c2020c31039030df057faee; no cross-repository integration claim.

## Delivery
State: Needs validation
Branch/PR: codex/lane-p-p05a-outbox-20261215 (local only; no remote PR admission)
Commit SHA: self
Completion %: 79
