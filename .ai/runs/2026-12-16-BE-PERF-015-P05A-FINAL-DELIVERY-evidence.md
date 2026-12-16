# BE-PERF-015 P05A final delivery evidence

Evidence format: v2
Prompt ID: BE-PERF-015-P05A-FINAL-DELIVERY
Queue: user-assigned
Agent/tool: Codex
Model provider: unknown-not-exposed
Model name/id: unknown-not-exposed
Client/IDE: unknown-not-exposed
Run mode: tests
Token budget: high
Started at UTC: 2026-12-16T12:12:37Z
Completed at UTC: 2026-12-16T12:24:14Z
Elapsed time: 11m 37s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001
How this run avoids prior mistakes: separate provider proof, exact inputs, stable identity and ownership.
Owner/hypothesis: BE-PERF-015 owns atomic practice settlement and session-keyed post-session dispatch intent.
Files inspected: 24
Files changed: 10
Searches: 13
Validation runs: 8
Failed retries: 1

## Outcome
- Original candidate `11c4cb68f0badecb387792684d96782ccd62d8dd` is retained. Main `7c79098e458cdd2886d8b00a4baa08689ae44aac` was merged without rewriting history to align the PR validation tree.
- Historical RED on `aa69c16455e56011610434735bea612ee87cac2c` exposed a missing completion outbox row. The existing implementation stores one session-keyed intent with the authoritative completion.
- BE-PERF-015 requires the atomic intent and post-session enqueue. BE-PERF-016 owns at-least-once outbox claim and retry. BE-PERF-009 explicitly permits bounded, best-effort in-memory weakness processing. Its queue may reject work and its worker may time out. BACKEND-TEST-031 owns scheduler coverage.
- Successful Hangfire submission does not prove downstream execution. Partial acceptance can duplicate recomputation jobs. The authoritative session, XP and counters are settled in the completion transaction.
- Independent read-only review of `11c4cb68f0badecb387792684d96782ccd62d8dd` passed the durable-dispatch boundary. Final exact-head review and hosted proof are recorded in the owning PR.

## Verification matrix
- Start retry. `StartSessionAsync_UnkeyedRetry_CreatesDistinctSessions` proves two distinct IDs for identical unkeyed requests. The current start DTO has no operation key. Idempotent start is unproven.
- Answer replay and conflict. `SubmitAnswerAsync_DuplicateReplay_ReturnsSettledSnapshot_AndSkipsDuplicateWrites` and `SubmitAnswerAsync_SameItemDifferentPayload_ReturnsConflict` pass on SQLite.
- Concurrent answer and completion. `SubmitAnswerAsync_ConcurrentIdenticalSubmissions_SettleOnce` and `CompleteSessionAsync_ConcurrentDuplicates_SettleOnce_AndCreateOneOutboxIntent` require PostgreSQL execution.
- Durable intent and restart. `CompleteSessionAsync_PersistsOneSessionKeyedDispatchIntent_AndReplayDoesNotDuplicateIt` and `CompletionIntent_AfterContextRestart_DuplicateDispatchKeepsIdentityWithoutResettlement` pass on SQLite. The latter reopens the database and invokes dispatch twice. It does not execute Hangfire workers.
- Partial dispatch and disabled client. `PracticeCompletionDispatch_PartialFailureCanRetryWithStableSessionWorkIdentity` and `PracticeCompletionDispatch_DisabledBackgroundClientDoesNotReportAcceptedWork` pass with recording clients.
- Cancellation. `CompleteSessionAsync_CancellationBeforeCommit_RollsBackCompletionAndOutboxIntent` and `SubmitAnswerAsync_CancellationBeforeCommit_RollsBackAllMutations` pass on SQLite.
- Cross-account. `CompleteSessionAsync_WrongUserCannotCreateCompletionIntent` and `SubmitAnswer_OtherUserSession_ThrowsNotFound` pass in local service tests.

## Validation
Validation run: Local source input `9facb2305feee2607cf76723be00c75ae504f81d`. Release build succeeded with CoreCompile for all projects and exit 0 after a no-shared-compilation recovery.
Validation run: `python scripts/run_guarded.py --timeout-seconds 300 --idle-timeout-seconds 120 -- dotnet build tests/MathLearning.Tests/MathLearning.Tests.csproj -c Release --no-restore -m:1 -p:BuildInParallel=false -p:UseSharedCompilation=false --verbosity normal`. PowerShell arguments containing colons were quoted.
Validation run: Freshly compiled Release binaries passed 19/19, failed 0, skipped 0. PracticeSessionIdempotencyTests 10/10, PracticeSessionServiceIntegrationTests 5/5, HangfireOutboxIsolationTests 3/3, OutboxBatchProcessorTests 1/1.
Validation run: `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj -c Release --no-build --no-restore --filter "((FullyQualifiedName~PracticeSessionIdempotencyTests&FullyQualifiedName!~Concurrent)|FullyQualifiedName~PracticeSessionServiceIntegrationTests|FullyQualifiedName~HangfireOutboxIsolationTests|FullyQualifiedName~OutboxBatchProcessorTests)&Category!=PostgresProvider" --logger "trx;LogFileName=p05a-local.trx" --results-directory <isolated-results>`. Exit 0.
Validation not run: Local PostgreSQL was not retried with unchanged credentials after prior 28P01. Hosted exact-head provider proof is required. SQLite and recording clients do not establish Npgsql or real Hangfire execution.
Validation run: A synchronized clean rebuild timed out during shared compilation. A fresh non-shared compiler build then succeeded. NuGet packages were restored to a private cache from an isolated feed after the previous global cache was incomplete.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001.
Waste: Shared compiler idle timeout. Recovery used separate compilation. The search budget was exceeded, so the evidence score is capped at 79.
Missed: No idempotency key for practice start is supplied by the current public contract.
Follow-up: Inspect exact-head hosted PostgreSQL test results and independent review in the PR receipt.
Residual risk: Derived weakness processing remains best-effort. Downstream job execution can repeat or fail after successful dispatch.
Documentation impact: Updated the BE-PERF-015 owner and this evidence log.
Cross-repo impact: D-08 remains an owner decision. No mobile or staging runtime proof is claimed.

## Delivery
State: Needs validation
Branch/PR: codex/lane-p-p05a-outbox-20261215. PR receipt records exact-head checks and delivery.
Commit SHA: self
Completion %: 79
