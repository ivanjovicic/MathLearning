# ML-20261228-BACKEND-DATA-INTEGRITY-R3 Evidence

Evidence format: v2
Prompt ID: ML-20261228-BACKEND-DATA-INTEGRITY-R3
Queue: user-assigned
Agent/tool: unknown-not-exposed
Model provider: unknown-not-exposed
Model name/id: unknown-not-exposed
Client/IDE: unknown-not-exposed
Run mode: known-fix
Token budget: high
Started at UTC: 2026-12-27T23:06:03Z
Completed at UTC: 2026-12-27T23:24:19Z
Elapsed time: approximately 19 minutes
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-AUTH-001, BACKEND-MISTAKE-CI-001, BACKEND-MISTAKE-SCOPE-001
How this run avoids prior mistakes: apply BACKEND-MISTAKE-EVIDENCE-001; apply BACKEND-MISTAKE-VALIDATION-001; apply BACKEND-MISTAKE-AUTH-001; apply BACKEND-MISTAKE-CI-001; apply BACKEND-MISTAKE-SCOPE-001
Owner/hypothesis: PR #75 device ownership; account deletion between existence check and save can orphan device and state.
Files inspected: 18
Files changed: 12
Searches: 4
Validation runs: 8
Failed retries: 3

## Outcome
- Add restrictive account foreign keys for device and sync state. Map a concurrent account removal to 401 without persisting either record.
- Preserve existing data and reject migration if orphan rows exist. Document deletion policy, preflight and rollback.

## Changed paths
- API migration, designer and snapshot; device and state EF configurations; SyncService.
- PostgreSQL lifecycle and migration drift tests, database migration and mobile API documentation, this evidence log.

## Validation
Validation run: focused .NET filter covering SQLite progress 18, PostgreSQL progress 19, progress integration 5, sync service 9, device endpoint 1 and lifecycle PostgreSQL 7. Initial run 58/59, exit 1 due to an outdated deletion fixture. Corrected fixture and reran the affected restriction assertion; PostgreSQL reports 23001 for RESTRICT, exit 1 for the initial assertion, then 1/1 exit 0 after correction.
Validation run: added valid-record migration upgrade probe 1/1 exit 0. The original focused run also passed account deletion during registration, orphan migration rejection, concurrent registration and rollback. PostgreSQL required flag was 1. Documentation full links and agent system checks passed.
Validation run: hosted Database Validation 52186657892 failed with 1464/1466 passed; schema-from-zero 7/7 passed. Agent System 52186657849 passed. The failures were a stale last-migration assertion and PostgreSQL 16 returning 23503 for RESTRICT instead of local PostgreSQL 18's 23001.
Validation run: updated both test assertions to preserve the migration ordering and named FK guarantees across PostgreSQL versions. Fresh Release compilation and focused rerun 2/2, exit 0. New exact-head hosted verification pending.
Validation run: isolated PostgreSQL migration up/down preserved one synthetic device and state and removed only the two new constraints, exit 0.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001 repeated; prevention=assert named FK violations across supported PostgreSQL versions and account for the new migration in ordering tests.
Waste: initial tests assumed unrestricted deletion, one PostgreSQL SQLSTATE and an unchanged last migration.
Missed: no production data inspection or deployment.
Follow-up: independent review of the corrected exact PR head and owner approval of the restrictive deletion policy.
Residual risk: migration rejects existing orphan rows; retention and any remediation require owner approval.
Documentation impact: updated docs/database-migrations.md and docs/mobile_api_contract.md.
Cross-repo impact: yes - mobile handoff updated, mobile source untouched.

## Delivery
State: Needs validation
Branch/PR: https://github.com/ivanjovicic/MathLearning/pull/75
Commit SHA: self
Completion %: 75
