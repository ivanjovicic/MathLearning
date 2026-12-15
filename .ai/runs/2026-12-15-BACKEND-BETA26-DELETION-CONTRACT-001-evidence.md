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
Completed at UTC: pending independent review and coordinator preflight
Elapsed time: in progress
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-AUTH-001, BACKEND-MISTAKE-AUTH-002, BACKEND-MISTAKE-VALIDATION-002
How this run avoids prior mistakes: preserve exact counts/exit codes, distinguish contract-model from endpoint/provider proof, and keep P06B blocked until owner decisions exist.
Owner/hypothesis: P06A direct assignment, Investigation only. Hypothesis: both registered EF models can be enumerated without opening a database and a pure in-memory model can test proposed deletion state invariants. Falsifier: user-owned stores or state transitions require live production/provider behavior to identify.
Files inspected: source/docs inventory recorded in contract and handoff; metadata probe enumerated API/App model types without querying a database.
Files changed: 5
Searches: focused source inventory and owner-route searches; no generated queue or new prompt
Validation runs: 3 (one initial compile failure corrected; one focused model pass; one separate P05A matrix with provider NOT_RUN cases)
Failed retries: 0; the initial compile error was corrected before the successful model run.

## Outcome
- P06A artifacts prepared locally; no endpoint, migration, production cleanup, queue admission, or policy decision made.
- Data map enumerated from EF metadata: `ApiDbContext` 77 entity types / 63 with user, account or actor-shaped identity fields; `AppDbContext` 13 / 7. Both models were inspected with closed connections; overlapping tables were not double-counted as stores.
- P06A contract model: **9/9 passed**; exact assertions cover lifecycle, duplicate replay, conflicting idempotency payload, cross-user denial, cancel/claim race, invalid transitions, partial failure/retry without duplicate completed steps, status capability after session revocation, and tombstone/write behavior.
- Independent Auth/privacy review has not yet been obtained. Product/privacy decisions and remote delivery remain open.

## Changed paths
- `.ai/runs/2026-12-15-BACKEND-BETA26-DELETION-CONTRACT-001-contract-v1.md` — source-backed EF map and proposed API contract.
- `.ai/runs/2026-12-15-BACKEND-BETA26-DELETION-CONTRACT-001-d02.md` — A/B/C decision package.
- `.ai/runs/2026-12-15-BACKEND-BETA26-DELETION-CONTRACT-001-content-handoff.md` — read-only DTO mapping with repository SHAs and manifest hash.
- `tests/MathLearning.Tests/Contracts/AccountDeletionContractModelTests.cs` — pure in-memory `CONTRACT_MODEL`.
- This run log.

## Validation
- `dotnet --info`: SDK `10.0.402`; installed SDKs include `8.0.422`, `10.0.116`, `10.0.402`; no `global.json`; test project targets `net8.0`. No SDK pin was added.
- `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --filter FullyQualifiedName~AccountDeletionContractModelTests --logger "console;verbosity=normal"`: **exit 0; 9 passed, 0 failed** after fixing one CS0121 assertion-overload compile error. No PostgreSQL or production service was required.
- EF metadata probe at source SHA `447221458e92206ac443475bb7cb9780ae6ce55e`: constructed both contexts with Npgsql model options, inspected `context.Model`; reported `connectionState=Closed`. No DB connection/query or mutation.
- Separate P05A focused check: `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --no-restore --filter FullyQualifiedName~PracticeSessionIdempotencyTests --logger "console;verbosity=normal"`: exit 1, 3 passed / 2 failed before database creation due PostgreSQL SQLSTATE `28P01` for configured `postgres` credentials. Provider cases are **NOT_RUN**, not product failures; credentials were not retried. Existing historical run at `4153558c84bb906f4462ac9759536b02f6b2370b` passed 5/5 on its exact tree; current focused test file is unchanged, while `PracticeSessionService` differs only in session-start topic/subtopic selection and no-questions handling. No conclusion that current provider proof is green.
- Docs/evidence validators: pending candidate commit.
- Hosted Actions: not started; coordinator preflight required before hosted execution.

## Exceptions and learning
- The pure model proves only the proposed state machine. It is not endpoint, authentication middleware, EF, PostgreSQL, transaction, cleanup worker, backup, or production deletion proof.
- P05A answer/completion evidence remains historically green for its old exact tree. Current PostgreSQL concurrency tests could not authenticate locally; no unchanged-credential retry was made.
- Source inspection found a separate P05A reliability question: completion commits before `EnqueuePostSessionJobsAsync`; a crash in that gap can lose derived jobs. Closed unmerged PR #13 proposed a session-keyed outbox but is not an active admitted owner. Confirm whether that gap belongs to BE-PERF-015 acceptance before any new change.
- P09B inspection found legacy `/offline-submit` and `/batch-submit` can create a quiz session with no issued snapshot and grade against the current `Question`. Current mobile classic quiz requires an online `/api/quiz/start` session and does not reference these legacy routes, so current beta classic-quiz reachability is not established; older-client reachability remains unknown. Daily SRS also has a cached local path that can queue ID + client `isCorrect` to `/api/quiz/srs/update`; this is a separate progress-integrity residual requiring P09B owner disposition. No P09B code change is included in this P06A lane.
- Content handoff is read-only; draft has 88 items and exact SHA above; category/subtopic IDs and pack binding remain unknown; teacher approval is pending.

## Documentation impact
- No durable product contract or manifest changed. Proposed contract, decision memo, and mapping stay under `.ai/runs/` until accepted by owners.
- Cross-repo impact: mobile SHA `828ee257eadadfde6c2020c31039030df057faee` and private content SHA `3617de0caf41baa699da32283fbd00546fd5a811` were read only; no source changes.

## Delivery
State: Local candidate; coordinator preflight and independent Auth/privacy review pending
Branch/PR: `codex/lane-p-p06a-deletion-20261215`; no PR created
Commit SHA: self
Main SHA before work: `447221458e92206ac443475bb7cb9780ae6ce55e`
Exact `origin/main` verification: pending final refresh
Additional paid Actions expenditure: USD 0
Completion %: 80
Residual owner: product/privacy owner for D-02 and deletion policy; backend-auth/security reviewer; coordinator for remote write and hosted admission.
