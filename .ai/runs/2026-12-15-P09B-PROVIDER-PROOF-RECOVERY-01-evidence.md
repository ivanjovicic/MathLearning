# P09B-PROVIDER-PROOF-RECOVERY-01 Evidence

Evidence format: v2
Prompt ID: P09B-PROVIDER-PROOF-RECOVERY-01
Queue: user-assigned
Agent/tool: unknown-not-exposed
Model provider: unknown-not-exposed
Model name/id: unknown-not-exposed
Client/IDE: unknown-not-exposed
Run mode: tests
Token budget: medium
Started at UTC: 2026-12-15T18:25:15Z
Completed at UTC: 2026-12-15T18:52:52Z
Elapsed time: 20m 21s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001
How this run avoids prior mistakes: apply BACKEND-MISTAKE-EVIDENCE-001; apply BACKEND-MISTAKE-VALIDATION-001; apply BACKEND-MISTAKE-IDEM-001; apply BACKEND-MISTAKE-IDEM-002; apply BACKEND-MISTAKE-XREPO-001
Owner/hypothesis: P09B offline-submit persists through ApiDbContext, so the existing Npgsql test factory can prove its regression cases without touching production code; falsifier: durable writes or transaction effects route through AppDbContext or the provider gate cannot reliably run.
Files inspected: 15
Files changed: 2
Searches: 13
Validation runs: 16
Failed retries: 2

## Outcome
- Prepared a local PostgreSQL regression fixture for P09B using the existing isolated database and Npgsql API factory; relevant endpoint, XP and outbox writes use ApiDbContext.
- The provider test compiles and explicitly skips when PostgreSQL execution is not required; final selector uses First for a multi-option question. Invalid missing/foreign/legacy/unissued session requests now also prove no session was created or changed. With the gate disabled, 1 test skipped and no PostgreSQL connection was attempted.

## Changed paths
- tests/MathLearning.Tests/Endpoints/OfflineBatchSubmitPostgresTests.cs
- .ai/runs/2026-12-15-P09B-PROVIDER-PROOF-RECOVERY-01-evidence.md

## Validation
Validation run: POSTGRES_PROVIDER_TESTS_REQUIRED=0 dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --no-restore --filter FullyQualifiedName~OfflineBatchSubmitPostgresTests — final rerun after rejected-session snapshot assertions: build passed; 0 passed, 0 failed, 1 skipped, 1 total; exit 0; PostgreSQL assertions NOT_RUN. | python scripts/check_documentation_health.py --full-links — 30 documents, 0 failures; python scripts/validate_agent_system.py — 0 failures; git diff --check — pass.
Validation not run: PostgreSQL provider assertions not run locally because qualified credentials/provider are unavailable; do not retry prior SQLSTATE 28P01 credentials. No hosted workflow dispatched under coordinator direction.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001 repeated; prevention=use explicit xUnit Skip and the workflow's exact provider flag; route the existing gate mismatch to its owner.
Waste: Initial agent_run plan used unsupported area 'database'; corrected once to supported area 'idempotency'. No provider retry.
Missed: The existing QuizAnswerSettlementPostgresTests checks POSTGRES_PROVIDER_VALIDATION_REQUIRED, while Database Validation sets POSTGRES_PROVIDER_TESTS_REQUIRED; its assertions return early in that workflow and this provider-gate defect was not repaired in this P09B-owned test-only scope.
Follow-up: Obtain exact-head independent review after final candidate commit and candidate-specific coordinator admission before updating PR #71; route the mismatched existing gate to its authoritative test/workflow owner.
Residual risk: The new test has not executed PostgreSQL assertions; full prior 1393/1393 CI and the existing 26/26 focused run do not close this provider gate.
Documentation impact: Updated this run evidence only; no runtime endpoint, route, API inventory or workflow changes.
Cross-repo impact: Read mobile beta v9 register at SHA 828ee257eadadfde6c2020c31039030df057faee; mobile source unchanged. No content import or publication.

## Delivery
State: Blocked
Branch/PR: codex/lane-p-p09b-offline-20261215 local candidate descends from frozen 49e64cb1; PR #71 remains frozen at 49e64cb1d1faa1bc1530846937164f6c19e9e27f; no remote write; paid Actions USD 0.
Commit SHA: self
Completion %: 79
