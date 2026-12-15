# BACKEND-BETA26-DELETION-CONTRACT-001 Evidence

Evidence format: v2
Prompt ID: BACKEND-BETA26-DELETION-CONTRACT-001
Queue: user-assigned
Agent/tool: Codex
Model provider: OpenAI
Model name/id: GPT-6
Client/IDE: Codex desktop
Run mode: audit
Token budget: high
Started at UTC: 2026-12-15T16:17:10Z
Completed at UTC: 2026-12-15T17:10:13Z (local candidate phase; task remains in progress)
Elapsed time: 00:53:03
Phase time breakdown: source inventory and contract 00:31:00; model and proof 00:14:00; review and evidence 00:08:03
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-AUTH-001, BACKEND-MISTAKE-AUTH-002, BACKEND-MISTAKE-VALIDATION-002
How this run avoids prior mistakes: preserve exact counts/exit codes, distinguish CONTRACT_MODEL from endpoint/provider proof, and keep P06B blocked until owner decisions exist.
Owner/hypothesis: P06A direct assignment, Investigation only. Hypothesis: both registered EF models can be enumerated without opening a database and a pure in-memory model can test proposed deletion state invariants. Falsifier: user-owned stores or state transitions require live production/provider behavior to identify.
Files inspected: 50
Files changed: 5
Searches: 25
Validation runs: 9
Failed retries: 0
Mistakes observed: none
Waste: one initial model-test build exposed an ambiguous xUnit overload; fixed before the passing run. Evidence scripts also identified that proposal documents belong outside `.ai/runs`; moved before final validation.
Missed: independent Auth/privacy review and product D-02 policy decisions are not yet obtained.
Follow-up: coordinator preflight with exact candidate SHA, changed paths, focused proof and expected CI; request independent Auth/privacy review; refresh origin/main after authorized delivery.
Residual risk: proposed contract only; no endpoint, provider, transaction, cleanup worker, external store, backup, child-account or production deletion proof.
Documentation impact: no durable product document/manifest changed; proposal documents are under `.ai/proposals/BACKEND-BETA26-DELETION-CONTRACT-001/`.
Cross-repo impact: mobile main `828ee257eadadfde6c2020c31039030df057faee` and private content main `3617de0caf41baa699da32283fbd00546fd5a811` were read only; no cross-repo source changes.

## Outcome
- P06A artifacts prepared locally; no endpoint, migration, production cleanup, queue admission, or policy decision made.
- EF metadata probe at backend source `447221458e92206ac443475bb7cb9780ae6ce55e`: `ApiDbContext` 77 entity types / 63 with user, account or actor-shaped identity fields; `AppDbContext` 13 / 7. Both contexts reported closed connections; overlapping table mappings were not double-counted as stores.
- P06A `CONTRACT_MODEL`: **9/9 passed**. Assertions cover lifecycle, duplicate replay, conflicting idempotency payload, cross-user denial, cancellation/claim race, invalid transitions, partial failure/retry without reapplying completed cleanup steps, status capability after session revocation, and mutation tombstone behavior.
- Independent Auth/privacy review has not yet been obtained. Product/privacy decisions and remote delivery remain open.

## Changed paths
- `.ai/proposals/BACKEND-BETA26-DELETION-CONTRACT-001/contract-v1.md` — source-backed EF map and proposed API contract.
- `.ai/proposals/BACKEND-BETA26-DELETION-CONTRACT-001/d02.md` — A/B/C decision package.
- `.ai/proposals/BACKEND-BETA26-DELETION-CONTRACT-001/content-handoff.md` — read-only DTO mapping with repository SHAs and manifest hash.
- `tests/MathLearning.Tests/Contracts/AccountDeletionContractModelTests.cs` — pure in-memory contract model.
- This run log.

## Validation
- `dotnet --info`: SDK `10.0.402`; installed SDKs include `8.0.422`, `10.0.116`, `10.0.402`; no `global.json`; test project targets `net8.0`. No SDK pin was added.
- `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --no-restore --filter FullyQualifiedName~AccountDeletionContractModelTests --logger "console;verbosity=normal"` on candidate `d7644e2f74b1dacc30956c6a38ef065cd4e43ed1`: **exit 0; 9 passed, 0 failed**. No PostgreSQL or production service was required.
- EF metadata inspection constructed both contexts with Npgsql model options and read `context.Model`; `connectionState=Closed`. No database connection/query or mutation.
- P05A focused check: `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --no-restore --filter FullyQualifiedName~PracticeSessionIdempotencyTests --logger "console;verbosity=normal"`: exit 1, 3 passed / 2 failed before database creation due PostgreSQL SQLSTATE `28P01` for configured `postgres` credentials. Provider cases are **NOT_RUN**, not product failures; credentials were not retried.
- `python scripts/check_documentation_health.py --full-links`: exit 0, 30 documents, 0 failures.
- `python scripts/validate_agent_system.py`: exit 0, 0 failures.
- `python scripts/validate_agent_evidence.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --verify-git`: first attempt flagged proposal placement and missing numeric evidence fields; those issues are being corrected. Rerun pending.
- `python scripts/analyze_agent_runs.py --changed-from 447221458e92206ac443475bb7cb9780ae6ce55e --fail-on-regression`: first attempt flagged proposal placement and incomplete elapsed/throughput metadata; those issues are being corrected. Rerun pending.
- Historical P05A run at `4153558c84bb906f4462ac9759536b02f6b2370b` passed 5/5 on that exact tree; current test file is unchanged, while `PracticeSessionService` differs only in session-start topic/subtopic selection and no-questions handling. Do not claim the current PostgreSQL concurrency proof is green.
- Hosted Actions: not started; coordinator preflight is required before hosted execution.

## Owner dispositions
- P05A: current local suite has 3/5 executed tests passing and 2 PostgreSQL concurrency tests NOT_RUN due authentication failure. Core settlement assertions exist. Completion commits before `EnqueuePostSessionJobsAsync`; a crash in that gap can lose derived jobs. Closed, unmerged PR #13 proposed a session-keyed outbox; confirm whether that reliability gap belongs to BE-PERF-015 acceptance before any change.
- P09B: legacy `/offline-submit` and `/batch-submit` can create a quiz session with no issued snapshot and grade against the current `Question`. Current mobile classic quiz requires an online `/api/quiz/start` session and does not reference these legacy routes; current beta reachability is not established and older-client reachability is unknown. Daily SRS also has a cached local path that can queue question ID plus client `isCorrect` to `/api/quiz/srs/update`; this separate progress-integrity residual requires the existing P09B owner disposition. No P09B source change is included in this P06A lane.
- Content: draft has 88 items, exact SHA `e72d6a788046b59f357eb19f84a6d6df61faca458675882fead2793ccd6ef839`; `CategoryId`, `SubtopicId`, pack binding and teacher approval remain pending.

## Delivery
State: In progress
Branch/PR: `codex/lane-p-p06a-deletion-20261215`; no PR created
Commit SHA: self
Main SHA before work: `447221458e92206ac443475bb7cb9780ae6ce55e`
Exact `origin/main` verification: pending authorized delivery
Additional paid Actions expenditure: USD 0
Completion %: 79
Residual owner: product/privacy owner for D-02 and deletion policy; backend-auth/security reviewer; coordinator for remote write and hosted admission.
