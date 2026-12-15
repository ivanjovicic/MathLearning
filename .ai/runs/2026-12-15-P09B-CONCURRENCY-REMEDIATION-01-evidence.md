# P09B Concurrency Remediation Evidence

Evidence format: v2
Prompt ID: P09B-CONCURRENCY-REMEDIATION-01
Queue: user-assigned
Agent/tool: Codex
Model provider: OpenAI
Model name/id: Codex
Client/IDE: Codex desktop
Run mode: known-fix
Token budget: high
Started at UTC: 2026-12-15T19:51:57Z
Completed at UTC: 2026-12-15T20:14:07Z
Elapsed time: 22m 10s
Files inspected: 20
Files changed: 5
Searches: 5
Validation runs: 17
Failed retries: 2
Subagents: 1
Delegation reason: coordinator-required exact-candidate security/settlement review, bounded to this P09B diff
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001
How this run avoids prior mistakes: preserves provider red result; unwraps only named retryable PostgreSQL failures; preserves answer identity and atomic transaction; records exact local skip and remote pending state.
Owner/hypothesis: Existing P09B owner / PR #71. Concurrent identical requests both pass the existing-answer barrier, but one receives HTTP 500. Likely causes are a wrapped PostgreSQL `40001` or `23505` on `UX_UserAnswers_NoDuplicate`; exact SQLSTATE/constraint is not yet observed. Falsifier: test-local diagnostics report a different failure class or named constraint.

## Outcome
- Prepared one local P09B runtime/test candidate. The helper now retries nested PostgreSQL serialization failures and only explicitly allowed unique constraints; offline settlement adds the existing authoritative answer-identity index to its allowlist. The PostgreSQL test retains all success and exactly-once assertions and records sanitized provider failures/retries.
- `ApiDbTransactionHelpers` caller inventory: idempotent quiz answer, legacy quiz answer, offline batch settlement, and SRS update. Only the offline batch adds the answer-identity unique constraint; shared retry remains bounded at three attempts.

## Changed paths
- `src/MathLearning.Api/Endpoints/ApiDbTransactionHelpers.cs`
- `src/MathLearning.Api/Endpoints/QuizEndpoints.cs`
- `tests/MathLearning.Tests/Endpoints/ApiDbTransactionHelpersRelationalTests.cs`
- `tests/MathLearning.Tests/Endpoints/OfflineBatchSubmitConcurrentPostgresTests.cs`
- `.ai/runs/2026-12-15-P09B-CONCURRENCY-REMEDIATION-01-evidence.md`

## Validation
- Baseline exact-head provider failure retained: [Database Validation 49628856618](https://github.com/ivanjovicic/MathLearning/actions/runs/49628856618), head `51f4d07c5c2014020ffc5bef21e3313d94b2eb84`; build pass, schema-from-zero 7/7, suite 1394 pass / 1 fail / 0 skip / 1395 total. The Npgsql-gated concurrent test reached both barriers and one response was HTTP 500; later exactly-once assertions did not run. [Agent System Validation 49628856566](https://github.com/ivanjovicic/MathLearning/actions/runs/49628856566) passed.
- `POSTGRES_PROVIDER_TESTS_REQUIRED=0; python scripts/run_guarded.py --timeout-seconds 180 -- dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj -c Debug --no-restore --filter 'FullyQualifiedName~ApiDbTransactionHelpersRelationalTests|FullyQualifiedName~OfflineBatchSubmitConcurrentPostgresTests'` — final run 9 passed, 0 failed, 1 skipped, 10 total. The earlier compile attempt exposed an incorrect EF interceptor return type; it was corrected before the successful run.
- `POSTGRES_PROVIDER_TESTS_REQUIRED=0; python scripts/run_guarded.py --timeout-seconds 180 -- dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj -c Debug --no-restore --filter 'FullyQualifiedName~ApiDbTransactionHelpersRelationalTests|FullyQualifiedName~OfflineBatchSubmitCompatibilityTests|FullyQualifiedName~OfflineBatchRelationalAtomicityTests|FullyQualifiedName~OfflineAnswerTimestampIntegrationTests|FullyQualifiedName~OperationIdentityContractIntegrationTests|FullyQualifiedName~DurableQuizAttemptIngestEndpointTests|FullyQualifiedName~OfflineBatchSubmitConcurrentPostgresTests'` — 35 passed, 0 failed, 1 skipped, 36 total.
- `python -B scripts/check_documentation_health.py --full-links` — 30 documents, 0 failures. `python -B scripts/validate_agent_system.py` — 0 failures. `git diff --check` — pass.
- Local PostgreSQL execution after the fix: NOT_RUN. Docker CLI exists but its engine is unavailable; prior SQLSTATE `28P01` credentials were not retried. Provider-independent compilation/tests explicitly skipped the PostgreSQL fixture. `validate_agent_evidence.py --changed-from 51f4d07c` passed with 0 failures/warnings; `analyze_agent_runs.py --changed-from 51f4d07c --fail-on-regression` passed with 0 regressions. Full-link documentation health passed (30 documents/0 failures), Agent System Validation passed (0 failures), and `git diff --check` passed. Exact-SHA evidence binding will run after the final local commit.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-002. The concurrent duplicate acceptance gap was real; sequential replay proof did not cover two simultaneous requests. The helper did not inspect wrapped PostgreSQL errors and offline batch only allowlisted its audit constraint; exact SQLSTATE/constraint remains unconfirmed.
Waste: initial lane argument and run-log name collided with the existing P09B log; both were corrected without changing that evidence. Docker engine probe failed; no credential retry or repeated provider attempt.
Missed: exact server exception/SQLSTATE remains unavailable locally. The new test-local interceptor captures only exception type chain, SQLSTATE, constraint, command source, transaction events, retry attempt, response status and allowlisted response fields; no SQL, values, body details or PII.
Follow-up: exact-SHA independent review, then request candidate-specific coordinator GO before updating PR #71 and allowing ordinary CI. Keep PR #71 Draft; no merge without separate authorization.
Residual risk: provider execution of the correction and new diagnostics is still required; the published PR head remains the failing `51f4d07c` candidate until authorized delivery.
Documentation impact: no durable contract update. This restores the existing offline duplicate/replay semantics and changes no route, payload, schema or published contract.
Cross-repo impact: mobile main remains `828ee257eadadfde6c2020c31039030df057faee`, read-only. Prior inspection found no current mobile `/offline-submit` caller; no mobile sources changed.

## Delivery
State: In progress
Delivery details: local candidate only; remote update and CI held for exact-SHA independent review and candidate-specific coordinator GO.
Branch/PR: `codex/lane-p-p09b-concurrency-20261215` / existing Draft PR #71
Commit SHA: self
Completion %: 79
