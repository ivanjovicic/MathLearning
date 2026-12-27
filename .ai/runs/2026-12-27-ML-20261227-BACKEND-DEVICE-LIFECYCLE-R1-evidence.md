# ML-20261227-BACKEND-DEVICE-LIFECYCLE-R1 Evidence

Evidence format: v2
Prompt ID: ML-20261227-BACKEND-DEVICE-LIFECYCLE-R1
Queue: user-assigned
Agent/tool: Codex native Windows terminal
Model provider: OpenAI
Model name/id: Codex
Client/IDE: Codex desktop
Run mode: known-fix
Token budget: high
Started at UTC: 2026-12-27T07:15:30Z
Completed at UTC: 2026-12-27T08:04:43Z
Elapsed time: initial 30-minute window exceeded; additional time used for native test compilation and delivery
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-IDEM-001, BACKEND-MISTAKE-IDEM-002, BACKEND-MISTAKE-XREPO-001
How this run avoids prior mistakes: apply BACKEND-MISTAKE-EVIDENCE-001; apply BACKEND-MISTAKE-VALIDATION-001; apply BACKEND-MISTAKE-IDEM-001; apply BACKEND-MISTAKE-IDEM-002; apply BACKEND-MISTAKE-XREPO-001
Owner/hypothesis: SyncService registration overwrites the secret and reactivates revoked devices.
Files inspected: endpoint, service, validation, DTO, mapping, tests and contract owners
Files changed: 14
Searches: targeted source and ownership searches
Validation runs: focused baseline, linked-source build and PostgreSQL tests
Failed retries: initial full build timed out; changed to a bounded linked-source harness

## Outcome
- Registration creates once; active retries return a versioned conflict without changing the key. Revoked and foreign devices remain unchanged.
- Explicit owner-authenticated replacement uses a conditional update. Missing accounts are rejected. No schema migration or hardware fingerprint is introduced.
- Backend base: e5b512cca8e4d483514b58372536ea2eeb0f4156. Mobile main: aba59607a515f503a03d439636944f075b1f5510; no mobile device-secret implementation found in default-branch search.

## Changed paths
- Sync endpoints, service registration, service, validation, DTO and interface; focused service, endpoint and PostgreSQL tests.
- API inventory, OpenAPI, mobile contract and idempotency handoff; this evidence log.

## Validation
Validation run: baseline linked-source probe failed as expected (revoked became Active, key changed). Fresh linked-source probe passed after correction. Linked-source xUnit 13/13 passed, including PostgreSQL 4/4 with POSTGRES_PROVIDER_TESTS_REQUIRED=1.
Validation run: fresh Application, Infrastructure, API, Admin and IndexMaintenanceTool builds passed using existing project reference outputs with analyzers disabled. Native MathLearning.Tests fresh compilation and focused SyncServiceTests/SyncDeviceLifecycle run passed 14/14, including 4 PostgreSQL cases with POSTGRES_PROVIDER_TESTS_REQUIRED=1. The latest run includes the EF log secret assertion.
Validation run: isolated composition with PR #73/#74 source and tests passed 37/37 on the candidate before the final development-only sensitive logging change and test-only logging assertion. No PR branch was changed.
Validation not run: full local suite and mobile runtime. Hosted exact-head CI will provide full-suite proof where configured. No production or mobile runtime was invoked.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001
Waste: initial full build exceeded the guard; isolated compilation reused unchanged base dependencies.
Missed: full local suite and live mobile runtime were not proven.
Follow-up: mobile owner implements explicit replacement UX and secure storage; PR #73/#74 owners retain their branches.
Residual risk: in-flight requests may finish before revocation or rotation; orphan cleanup and revocation administration remain separate owner work.
Documentation impact: updated API inventory, OpenAPI and mobile contract handoff; sensitive EF parameter logging disabled for the API context.
Cross-repo impact: backend-only draft; existing mobile clients need to handle 409 and explicit replacement.

## Delivery
State: Draft delivery; no merge authorized
Branch/PR: codex/device-lifecycle-r1-20261227; PR URL recorded in delivery receipt
Commit SHA: self
Completion %: 0
