# Backend Cross-Repo / Current-Main Residual Queue — 2026-07-17

Backend baseline: `76693a1dc64872993dd02816b161943ed52ecb36`  
Flutter baseline reviewed: `0d01e940b325fcf5d58e4a1bba058f4bc3d752bb`  
Scope: proven uncovered backend behavior and exact disposition work only.

## Active prompts

| ID | Priority | Status | Prompt | Purpose |
|---|---:|---|---|---|
| `BACKEND-XREPO-ADAPTIVE-START-001` | P0 correctness | Done | [Open](backend_cross_repo/BACKEND-XREPO-ADAPTIVE-START-001.md) | Made adaptive session start replay-safe across timeout/restart using the existing idempotency ledger. Done 79% - Run log: `.ai/runs/2026-07-22-BACKEND-XREPO-ADAPTIVE-START-001-evidence.md`; Validation: `dotnet test`, `python scripts/run_guarded.py --timeout-seconds 180 -- dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --filter FullyQualifiedName~AdaptiveSessionStartIdempotency`, `dotnet build src/MathLearning.Api/MathLearning.Api.csproj -c Release --no-restore`, and `python scripts/check_documentation_health.py --context src/MathLearning.Api/Endpoints/AdaptiveEndpoints.cs` passed; Residual risk: SQLite concurrency proof is narrower than the prompt's PostgreSQL ideal; Commit: self|0ff1b051891ceeaa01606783e60db75e57c0747b. |
| `BACKEND-API-DB-020` | P0/P1 privacy | Done | [Open](backend_cross_repo/BACKEND-API-DB-020.md) | Replace persisted/public screenshot URL semantics with opaque private storage keys and an authorized streaming route. Done 100% - Run log: `.ai/runs/2026-07-22-BACKEND-API-DB-020-evidence.md`; Validation: `dotnet build`, `dotnet test` and `dotnet ef migrations has-pending-model-changes` passed; Residual risk: `021` still owns durable provider/deployment migration; Commit: `self|f5f6300`. |
| `BACKEND-API-DB-021` | P1 durability | Blocked | [Open](backend_cross_repo/BACKEND-API-DB-021.md) | Durable private screenshot provider/deployment migration is blocked on named platform/infrastructure owner authority to choose and provision the shared provider. Run log: `.ai/runs/2026-07-22-BACKEND-API-DB-021-evidence.md`. |
| `BACKEND-PR-DISPOSITION-001` | P1 queue integrity | Done | [Open](backend_cross_repo/BACKEND-PR-DISPOSITION-001.md) | Reviewed stale draft PR #3 against current main, closed it, and retained no unique still-needed tests. Done 79% - Run log: `.ai/runs/2026-07-22-BACKEND-PR-DISPOSITION-001-evidence.md`; Validation: `python scripts/validate_agent_prompt.py docs/prompt_queues/backend_cross_repo/BACKEND-PR-DISPOSITION-001.md`, `python scripts/check_documentation_health.py --full-links`, and `python scripts/validate_agent_evidence.py --changed-from ccb9031f119c0fc518c3aefa7034914b990dbeff --verify-git` passed; Residual risk: none; Commit: self. |

## Existing owners — do not duplicate

| Current problem/dependency | Canonical backend owner | Cross-repo action |
|---|---|---|
| Adaptive answer timeout, duplicate, conflict, cancellation and PostgreSQL race | `BE-PERF-012` in `backend_performance_followups_2026_07_03.md` | Flutter `CRIT16-FLOW-006` must cite and wait for this owner; refine the row/evidence rather than allocate another implementation ID. |
| Practice answer/completion exactly-once | `BE-PERF-015` | Keep separate from adaptive session start. |
| Auth/rate limiter multi-replica semantics left by `BACKEND-API-DB-017` | `BE-PERF-011` | No second limiter implementation/store. |
| Local latest-wins Adaptive provider publication | Flutter `CRIT26-ADAPTIVE-SESSION-001` | Backend prompts must not absorb mobile provider lifecycle. |

## Selection order

1. `BACKEND-XREPO-ADAPTIVE-START-001` may run in parallel with `BACKEND-API-DB-020` because paths are disjoint.
2. `BACKEND-API-DB-021` starts only after the private storage/read contract from `020` is main-verified.
3. `BACKEND-PR-DISPOSITION-001` is review-only and must not edit runtime in the same run.
4. `BE-PERF-012` and `BE-PERF-015` outrank any attempt to invent duplicate adaptive mutation prompts.

## Completion rule

No row is Done from documentation alone. Runtime prompts require focused behavior and counterexample tests, provider proof where named, synchronized contract docs, compact evidence and exact delivered-main verification. Review disposition requires a concrete PR close/supersede/retain decision with a named next owner.

## 2026-12-14 — Beta delivery v9: owner-authorized prompt intake (nonclaimable proposals and existing-owner handoffs)

User-authorized additive intake; not a new queue, new execution claim, new policy owner, or admission. Existing active entries, statuses, owners and canonical router remain unchanged. Pxx are stable coordination aliases, not a competing formal ID. Existing-owner references must resume/hand off to the named owner. New Draft (mobile) / Investigation or Blocked (backend) packets stay nonclaimable until normal admission, or may be assigned as a bounded direct-user task under AGENTS.md. Do not create another claim solely to execute an already-owned task. This appendix is the complete revised execution packet, derived from the 33 v8 cards, with shared contract below. If a historical card conflicts, this dated correction controls the proposal; canonical rules always prevail.

### Verified snapshot and decisions
mobile `de054fd8b49742f47810d23554d236acaa7d90b8`; backend `76d12d67df08c81ecba1b4f9f98d710ffc45f4c2`. Refresh relevant refs once before execution. #1000 and #1049 are merged and evidence-synchronized; main Quality [49326365056](https://github.com/ivanjovicic/Mathlearning-Mobile-App/actions/runs/49326365056) succeeded. #1049 merge ab1ed1ba, evidence de054fd8. Latest Autofill [49326364944](https://github.com/ivanjovicic/Mathlearning-Mobile-App/actions/runs/49326364944): required validate-autofill job 151783178521 success; optional propose-learning-prompts job 151783347156 fails at rolling merge preparation; not a blanket blocker. #1036 STAB26 remains Needs evidence sync at prior read; check current owning row. #1038 and #1025 existing Draft owners; #1014 NO-GO, #940 CLOSED. Backend #69 merged; no new backend PR at read. No new runtime proof, staging or billing settings verification is claimed.

**CI authority:** [owner DEC11 directive](https://github.com/ivanjovicic/Mathlearning-Mobile-App/pull/1040#issuecomment-7624152392) and mobile AGENTS.md §12A permit ordinary existing Actions without billing, quota, reservation, cost-only serialization, or another owner approval. The owner attested included-quota exhaustion stops execution without charges; do not re-investigate billing. Backend AGENTS.md §13 requires main delivery when focused proof, authority, and branch protections allow; advisory CI does not gate delivery. Normal authorized runners and required hosted checks may be used promptly. No purchase, paid service upgrade, settings mutation, manual speculative dispatch or weakened check. Actual platform allocation failure, required checks, independent review where required, explicit PR-specific HOLD and branch protection are real gates. Distinguish optional jobs from mandatory checks; cannot prove all future runner availability or effective protection from connector. A local proof is not replacement for required hosted evidence. No global coordinator slot just for costs; honor an actual existing candidate-specific coordination constraint and merge collision only. If runner fails, inspect exact job/step once, repair cause within authority or use already authorized suitable executor; preserve remote candidate and do other disjoint work. Do not poll unchanged queues.

### Decision register (do not ask twice)
| ID | State / safe execution now | Remaining external requirement |
|---|---|---|
| D-01 | User authorized this planning/intake revision and priority recommendations; start existing authorized or directly assigned bounded slices | Not blanket runtime/deploy/merge authorization |
| Direction | CONFIRMED 2026-11-09: ages 6–10, first pack tablica_mnozenja; no exam-prep launch, no #1014, no new child telemetry; manual aggregates; retain Q4 G/K thresholds and pricing hypotheses | No new commercialization/production decision |
| CI | CONFIRMED DEC09/DEC11 ordinary Actions; no billing or reservation gate | Actual required technical checks and available executors |
| D-02 | P06A inventory, model-test and contract options immediately; no production deletion or invented retention/guardian rule | Privacy/Auth owner: verified web path, categories/delete/anonymize/retention rationale and backups, reauth, guardian/processing rules; P06B affected implementation after decision |
| D-03 | Synthetic smoke and local adapter immediately, no live mutation | Authorized isolated staging origin/image/schema/rollback operator and explicit pilot publication scope |
| D-04 | Unsigned/test-only build preparation immediately | Authorized signer, physical devices, Play account and operator; do not ask for secret keys in chat |
| D-05 | Draft content, QA, blind/key review bundle now | Named independent teacher, exact hash approval; no pilot before approval |
| D-06 | PROPOSED notation and Serbian terminology per P07A; continue draft | Teacher confirms conventions, recheck changed items |
| D-07 | PROPOSED rubric/skill mapping/duplicate key and distribution; use local fixtures | Content/backend owner and teacher approve real mapping before publish |
| D-08 | Conservative proposed beta scope: Adaptive excluded unless proven and approved; prepare runtime exclusion proof now | Actual release scope confirmation and all-entry runtime proof, or provider settlement proof if enabled |
| D-09 | Paper/oral separate forms per confirmed Q4; proposed paper/open answers parent-administered | Teacher signs exact protocol/forms, operator confirms |
| D-10 | Parent summary excluded from proposed beta scope; test all entry points | Product/privacy scope confirmation and runtime exclusion evidence |
| D-11 | #1038 not assumed beta prerequisite; existing owner may resume authorized accessibility work | If explicitly made in scope, fresh proof including physical accessibility as required |
| D-12 | Plan B planning baseline, D0 Jan 18–20 2027 conditional; D14=D0+14, T=D14+3…7 | All CP5 GO, teacher, consent, families, actual operator; dates are not authority |
| D-13 | No new owner approval for ordinary isolated local/hosted provider test. Reuse qualified host receipt; 28P01 means provider NOT_RUN; don't probe again without cause change. Fake/model/unit work continues. | Actual valid isolated connection or executed exact-head hosted provider assertions; never send credentials |
| D-14 | Automatically select any already-authorized qualified host with actual repo SDK pin, lock, child-process/unzip/codegen and relevant platform checks. Do not wait for named host merely to prepare. | Actual available Flutter/Android executor; signer/devices separate |
| D-15 | Ordinary review/merge follows current canonical workflow; no generic fresh owner approval for routine authorized work, and no cost-based slot | Concrete independent review/required approval/explicit HOLD only where applicable |

### Shared execution contract (applies to every card below)
- Read the specific current source/owner and exact target once. Stop if completed, preserve existing claims and unpublished edits. Direct-user bounded tasks follow the repository's direct-user/user-assigned path; formal work uses canonical admission, lease and routing. Do not mechanically scan every queue, create duplicate PRs or change claim ownership. Phase budgets and minute-15 checkpoints are advisory, not artificial stops; actual formal leases and command watchdogs remain binding. Renew canonically or hand off with retrievable patch/artifact.
- Before edit: exact scope, clean/isolate baseline, minimal preflight, SDK/lock/required generated symbols or provider as applicable. Qualified receipts may be reused only for same environment/config and applicable proof. If connector-only, do not claim local execution. For provider auth failure use the already authorized hosted route if the exact job actually executes required tests; no repeated 28P01, shared credential changes, production DB or SQLite equivalence. For Flutter setup failures use qualified host, codegen before tests, documented guard; don't invent longer timeouts. Required unfiltered/full suite remains allowed where canonical. 
- First usable artifact early (patch, test, fixture, draft content, dry-run, actual evidence). Record command exit/elapsed/real executed pass-fail-skip and exact tested SHA. RED assertion is not retry. One cause-changing retry per same failure fingerprint, narrower canonical constraints win; after persistent blocker preserve actual work and route exact next action; do not abandon resolvable authorized work based on advisory budget. Run cheapest applicable checks, focused behavior, then mandatory gates; avoid redundant broad runs, no bypass. Freeze reviewed head; changed material inputs invalidate affected proof. Separate source/runtime proof from docs/evidence and from deployment.
- Publish through existing owner path as permitted. While required CI or review is waiting, work on disjoint eligible task, retain exact candidate; optional CI never artificially blocks delivery. Never self-approve an independent review; use canonical review distinction/fallback only within its limits. Do not relabel queued/skipped/unexecuted proof as PASS. Postmerge verify actual integration method and exact SHA/blobs, synchronize the existing log promptly if required main Quality red; no routine daily audit. Optional historical closeout batch only as needed. Preserve raw logs with retrievable location/hash; no secret/PII/child data.
- No production writes, secret sharing, new paid resources, unauthorized deploy/store/pilot, weakening checks, force-push, or #1014 changes. Ordinary Actions are explicitly authorized as above. No actual participant records in Git/chat; teacher approval not AI approval. Status and evidence type distinct; D1 artifact, D2 executed scoped proof, D3 independent accepted review, D4 verified-main delivery, D5 actual operator/content/device/pilot result as applicable. Only canonical completion unlocks dependent gates. Return exact repo/base/head, owned paths, artifact/hash, executed commands and counts, review/CI/merge status, wall vs command time, exact model/tool if exposed, one real blocker/next owner, reuse/invalidation. Never make a new governance artifact solely to report no change.

### Dispatch and release order
Three independent product lanes: R=P04A existing STAB26 owner, then P04B and P04C only when owning prerequisites terminal; P=P06A backend contract without DB, P06B separated backend→mobile/web after D-02; C=P07A 20 QA-clean questions, P07B pack, P07C local adapter can start as soon as representative fixture exists, teacher before real publication. P08 assessment forms separately; P09B/P05A/P09/P06C/P12A/P13 are disjoint eligible fallbacks (check actual path collision and decision, not blanket assignment). #1049 and #1000 no new execution. P02C optional, P03C existing #1025 continuation now dependency resolved; P03A existing owner only, not release blocker absent D-11. P01x/P11 last. Release: relevant integrated fixes and scope exclusions → P10F immutable input manifest → P10A + P05B independent actual proof → P10B → P10C; C1a teacher-approved exact content hash + C1b real playable ≥80 + R-ENV actual pilot environment, forms/consent/support/people → P12B. P12A and P13 synthetic prep before GO. Plan B tentative D0 Jan 18–20, 2027; CP1 Dec18/CP2 Dec23/CP3 Dec30/CP4 Jan6/CP5 Jan15 as planning checkpoints, move dates not gates. Never start real pilot simply because a calendar date passed.

### Queue routing and new proposals (nonclaimable)
| Alias | Owner / state | Objective / dependency |
|---|---|---|
| P04A/B/C, P10A | Existing STAB26 canonical release owner; retain statuses | Existing replay, merged suites, final verdict, signed Android proof; follow owning queue not duplicate |
| P02A/B, P03B | Existing evidence owner; #1000/#1049 CLOSED at snapshot | Only newly observed exact main-blocking evidence residual |
| P03A/C, P02C | Existing #1038/#1025/bot owner; conditional | Resume actual owner; no new competing branch |
| P05A/P09B | BE-PERF-015, existing cross-repo settlement/LEARN-QA owners | Proof residual, not duplicate implementation |
| P06A | BACKEND-BETA26-DELETION-CONTRACT-001 (Investigation) | Data map + proposed contract + executable model test, no endpoint, no DB prerequisite |
| P06B | BACKEND-BETA26-DELETION-IMPLEMENT-001 (Blocked D-02 and contract acceptance) | Separate admitted backend, mobile, web slices; no duplicate Auth owner |
| P06C | LEARN-PARENT-002 / actual scope owner (handoff) | Scope visibility and runtime negative routes |
| P07A | BETA26-CONTENT-BATCH-001 (Draft) | 20 new multiplication items + deterministic checker; reuse LEARN-QA-005 mapping, not a second mapping owner |
| P07B | BETA26-CONTENT-PACK-001 (Draft, after P07A) | Complete 88 draft items, teacher packet |
| P07C | CNT-02/CNT-04 existing proposed import/coverage owner (handoff) | Representative local fixture now; real approval + D-03 for publish |
| P08 | BETA26-ASSESSMENT-FORMS-001 (Draft) | A/B/T separate assessment inventory, no import |
| P09 | LEARN-QA-002/003/004 historical Done; existing flow owner | Only fresh uncovered regression, no reopening Done |
| P00/P01x/P05B/P10B/C/F/P11/P12A/B/P13 | Coordination aliases / Draft or existing release/content/pilot owner | Bounded cards below; confirm no overlapping owner before admission; external operator work is not automatic claim |

Full cards below are execution packets, not newly admitted active rows. Preserve existing canonical status; only normal admission or explicit bounded direct assignment starts new implementation.

### Backend execution cards (6)

### P05A — Practice-session idempotency: a fact for D-08

BACKEND. Confirm repository SDK/test contract; restore only if required. DB qualification is a separate reusable receipt keyed to test host, provider, schema and non-secret config identity. Probe only for provider-required work if no valid receipt or cause changed; 28P01 means provider assertions NOT_RUN, not a product defect. Do not request passwords in chat, alter shared credentials or connect to production. Use authorized isolated local DB or exact-head hosted Database Validation if its executed job proves the same cases. Unit/fake contract tests may proceed without DB; never claim provider equivalence. For a mutation, use existing authenticated principal, contract-appropriate idempotency and transactional consistency; test repeat, conflict, cancellation, cross-account denial and partial failure as applicable. Do not mandate idempotency keys on unrelated read-only work. No new package/migration/public contract unless admitted. Format/build, focused test, related tests then required gates.

**P1 · Wave 1b · Primer: DOTNET · Repo: `ivanjovicic/MathLearning` · Owner: settlement/contract owner · Paths: backend test projects only (production code only if a minimal fix is admitted) · Timebox: 30 min**

**Goal.** Decide D-08 with evidence: practice start/answer/complete retries are **PROVEN**, **DEFECT** (RED test) or **NOT_RUN** (provider blocked) — never infer NOT_IMPLEMENTED from missing execution.

**Inputs.** `tests/MathLearning.Tests/Idempotency/PracticeSessionIdempotencyTests.cs` already has 5 tests (5/5 on 01.08., historical). On 09.12 two of them (`CompleteSessionAsync_ConcurrentDuplicates_SettleOnce_AndEnqueueJobsOnce`, `SubmitAnswerAsync_ConcurrentIdenticalSubmissions_SettleOnce`) failed locally with 28P01 before the isolated DB was created — an environment failure, not a product result.

**Do.**
1. Use qualified-provider receipt or targeted probe only if needed. If 28P01 → do not retry until cause changes; use authorized exact-head hosted proof when it actually executes the required cases; continue with test mapping.
2. Map scenarios → existing tests: start retry, answer retry (same key/same payload), same key/different payload, complete retry, cross-user replay. Add assertions only for uncovered scenarios.
3. Run the filter `FullyQualifiedName~PracticeSessionIdempotency` with the provider variable set (locally or hosted).

**Done when.** One-line fact + test names + executed counts (provider env set: yes) delivered before Wed 23.12.

**v8 binding safeguards (override earlier wording in this card):** D-13 is a prerequisite only for real provider proof, not test inventory or unit work. Inspect actual test gating and the hosted job/test output; hosted workflow green with provider tests skipped is not proof. Preserve separate start/answer/complete and cross-user verdicts; mixed results are not blanket PROVEN. If new defect needs source patch outside admitted test paths, hand off to settlement owner.

### P05B — Staging backend smoke

OPERATOR. Only named authorized human runs real staging, device, signing or pilot action. Agent prepares synthetic scripts/checklists and verifies sanitized receipts. Before staging mutation verify origin, deployed image/commit, schema, isolated synthetic identity, rollback and authorization; before devices verify installed APK/split provenance from signed AAB (do not equate hashes). Before pilot verify all GO gates and approved consent, support, secure data handling; real participant records remain with operator outside agent/Git/chat; only approved aggregates. Scenario IDs and schema from current canonical source; sidecar binds input/artifact hash without modifying canonical JSON schema. NOT_APPLICABLE only with approved scope and runtime exclusion, no all-N/A PASS. Stop on safety, privacy or cross-account defect. Report each executed batch separately; incomplete set does not satisfy a gate.

**P0 · Wave 3 · Primer: OPERATOR · Needs: D-03, P10F input manifest · Timebox: agent prep 30 min; operator batches**

**Goal.** The 12 required backend scenarios executed on the approved staging backend, bound to the frozen candidate.

**Do.**
1. Now (agent): an executable synthetic smoke script for all 12 IDs read from `scripts/external_beta_evidence.py`, a dry run against a local test host, and the exact operator input list.
2. Operator, in batches: quiz first answer / same key same payload / same key different payload; SRS and Daily Run chest duplicates; season, fragment, cosmetic, coin, hint; failure mid-transaction; practice retry (or the approved exclusion with runtime proof per D-08).
3. Final `build/external-evidence/backend_smoke.json` only from the complete executed set, schema v1, bound to the P10F input hash.

**Done when.** All required IDs accepted, with partial batches explicitly incomplete.

**v8 binding safeguards (override earlier wording in this card):** Use current scenario ID list, not guessed labels; preparation may begin before P10F/D-03 using synthetic isolated host. Actual staging smoke requires approved frozen environment and operator. Keep canonical schema v1 unchanged, bind supplemental hash in separate manifest. First executed batch = partial D5 evidence only, not R2 completion.

### P06A — Account deletion: data map, contract, options, executable contract test

BACKEND. Confirm repository SDK/test contract; restore only if required. DB qualification is a separate reusable receipt keyed to test host, provider, schema and non-secret config identity. Probe only for provider-required work if no valid receipt or cause changed; 28P01 means provider assertions NOT_RUN, not a product defect. Do not request passwords in chat, alter shared credentials or connect to production. Use authorized isolated local DB or exact-head hosted Database Validation if its executed job proves the same cases. Unit/fake contract tests may proceed without DB; never claim provider equivalence. For a mutation, use existing authenticated principal, contract-appropriate idempotency and transactional consistency; test repeat, conflict, cancellation, cross-account denial and partial failure as applicable. Do not mandate idempotency keys on unrelated read-only work. No new package/migration/public contract unless admitted. Format/build, focused test, related tests then required gates.

**P0 · Wave 1 · Primer: DOTNET · Repos: backend (writes: one contract doc in the admitted docs path + a test patch) + mobile (read-only) · Owners: backend Auth/User owner, mobile Auth/User owner, privacy role · Planning estimate: bounded phases; canonical session/renewal applies**

**Goal.** P06B can start the day the owner decides D-02.

**Inputs.** On 14.12 no deletion endpoint, service or UI was found by code search in either repo; the only `MapDelete` under `src/MathLearning.Api/Endpoints` is the logs `/cleanup`. The search does not cover the Admin app runtime, websites or unindexed branches. Play requires an in-app request path and a working web resource; associated data is deleted or its retention justified and disclosed. Deletion ≠ logout or deactivation.

**Phase 1 (≤30 min) — data map.**
1. Confirm absence in `UserEndpoints.cs`, `AuthEndpoints.cs`, `docs/API_ENDPOINT_INVENTORY.md`, Admin user management; mobile `settings_screen.dart`, `user_api_service.dart`, `auth_client.dart`.
2. Build the inventory **from the EF model, not by reading every entity**: list every entity with a user foreign key or user-ID column (identity tables, refresh tokens/sessions, progress, XP/economy, SRS, practice, pending operations, feedback/bug reports, logs, files) with its delete behavior (cascade/restrict) from the model configuration. Add device-local caches from the mobile storage layer. **Artifact:** table `entity | key | FK behavior | proposed category (delete/anonymize/retain-with-reason) | owner | verified/unsearched`.

**Phase 2 (≤30 min) — contract and options.**
3. Contract: `POST /api/me/deletion-request` (idempotency key) and `GET /api/me/deletion-request`; states `requested → processing → completed | failed`; reauthentication; session/token revocation timing; status codes; wrong-account denial; guardian constraint for child accounts; mobile behavior (clear cache and pending operations at a safe point, then signed-out state); no PII in logs; processing period left to the owner.
4. D-02 options with effort, policy fit to verify, host and test approach: (a) authenticated web page served by the backend/Admin; (b) public page with a verified request process; (c) static page linking into the authenticated flow.

**Phase 3 (≤30 min) — executable contract test.**
5. A test that **runs now** against the contract model or an in-test fake (state machine, idempotent repeat, cross-user denial). Endpoint integration tests that cannot run before P06B stay in the patch as pending and are reported as BUILD_ONLY, never as PASS.
6. Review by the Auth owner + privacy role; the coordinator sends D-02 with the options.

**Done when.** Map + contract + options + executed contract test (D2 for what actually executed).

**Not in scope.** Endpoints, real users, retention or legal decisions, analytics.

**v8 binding safeguards (override earlier wording in this card):** No PostgreSQL probe required for contract model or data inventory. Use EF model plus bounded checks of non-EF stores (Identity, Redis, outbox, logs/feedback, object storage, backups and caches); mark unknown with owner. Contract is PROPOSED, not endpoint implementation. Resolve status access after token revocation: propose separate authenticated receipt/recovery or verified web support path with no account existence leak; no unauthenticated PII. Include deletion/request cancellation/race with sync, retention/backups and multi-device implications. A fake must be labeled contract-model only; don't implement production endpoints or claim cross-account endpoint proof. Record exact proposed paths before writing, no real data. D-02 decides legal retention/guardian/processing policy; no defaults.

### P06B — Account deletion: one implementation slice per session

BACKEND. Confirm repository SDK/test contract; restore only if required. DB qualification is a separate reusable receipt keyed to test host, provider, schema and non-secret config identity. Probe only for provider-required work if no valid receipt or cause changed; 28P01 means provider assertions NOT_RUN, not a product defect. Do not request passwords in chat, alter shared credentials or connect to production. Use authorized isolated local DB or exact-head hosted Database Validation if its executed job proves the same cases. Unit/fake contract tests may proceed without DB; never claim provider equivalence. For a mutation, use existing authenticated principal, contract-appropriate idempotency and transactional consistency; test repeat, conflict, cancellation, cross-account denial and partial failure as applicable. Do not mandate idempotency keys on unrelated read-only work. No new package/migration/public contract unless admitted. Format/build, focused test, related tests then required gates.

FLUTTER. Check current repo SDK pin, actual binary and generated-code prerequisites. Resolve locked dependencies; no lock churn unless authorized. Specify normal, negative and race cases before code; real test RED must fail on behavior, not setup. Test user-switch/logout during awaits, stale completion, route restore, offline ownership, 2x text/narrow viewport or semantics as relevant. Minimal owning-layer diff; no unrelated cleanup. Format/analyze changed files, nearest tests (canonical flags), relevant feature tests and required gates. Preserve displayable online vs locally playable distinction. Refresh only relevant refs before edit and delivery; no unapproved rebase/force push.

OPERATOR. Only named authorized human runs real staging, device, signing or pilot action. Agent prepares synthetic scripts/checklists and verifies sanitized receipts. Before staging mutation verify origin, deployed image/commit, schema, isolated synthetic identity, rollback and authorization; before devices verify installed APK/split provenance from signed AAB (do not equate hashes). Before pilot verify all GO gates and approved consent, support, secure data handling; real participant records remain with operator outside agent/Git/chat; only approved aggregates. Scenario IDs and schema from current canonical source; sidecar binds input/artifact hash without modifying canonical JSON schema. NOT_APPLICABLE only with approved scope and runtime exclusion, no all-N/A PASS. Stop on safety, privacy or cross-account defect. Report each executed batch separately; incomplete set does not satisfy a gate.

**P0 · Wave 2 (backend) → 3 (mobile, web) · Primer: DOTNET (backend) / FLUTTER (mobile) · Needs: approved P06A contract hash, D-02, scoped admission · One writer per repo · Planning estimate: bounded phases; canonical session/renewal applies**

**Goal.** One slice delivered per session, in this order: backend → mobile → web.

**Do.**
- **Backend:** start from the P06A tests as RED; implement request and processing; idempotency; revocation; deletion, anonymization or retention exactly per D-02; cross-user negatives; transaction rollback on failure; no resurrection of deleted data through a later sync/outbox; no PII in logs.
- **Mobile:** accessible Settings entry; confirmation with truthful consequences; call the endpoint or open the web path per D-02; show request status; after completion, clear local caches and pending operations, then sign out. Widget tests: wrong-user state, error, retry, A→B switch.
- **Web:** per the chosen D-02 option.

**Done when.** Each slice D3/D4. Integrated deletion counts as D5 only after the staging completion proof for a synthetic account (P10B, gate R-DEL).

**Not in scope.** Store listing or Data safety changes without evidence and owner approval.

**v8 binding safeguards (override earlier wording in this card):** Split into backend request/processing, mobile and web with independent path ownership. For status access after revocation and local cache clearing, follow approved D-02 contract; revoke/suspend at approved boundary and prevent pending sync resurrection immediately. Backend real integration tests required for cross-account, repeat, processing failure/retry, partial side effects, revocation, retained-data policy and retry after deletion. Use isolated provider proof; no prod data/migration. Mobile/web can build against versioned fixture before backend merge only if owner approves paths; merge/real staging depends on compatible backend. A static page alone is not a working verified request flow. Separate WEB scope/owner/test host; no unspecified website modification.

### P07C — Import adapter and playable round-trip for approved content

BACKEND. Confirm repository SDK/test contract; restore only if required. DB qualification is a separate reusable receipt keyed to test host, provider, schema and non-secret config identity. Probe only for provider-required work if no valid receipt or cause changed; 28P01 means provider assertions NOT_RUN, not a product defect. Do not request passwords in chat, alter shared credentials or connect to production. Use authorized isolated local DB or exact-head hosted Database Validation if its executed job proves the same cases. Unit/fake contract tests may proceed without DB; never claim provider equivalence. For a mutation, use existing authenticated principal, contract-appropriate idempotency and transactional consistency; test repeat, conflict, cancellation, cross-account denial and partial failure as applicable. Do not mandate idempotency keys on unrelated read-only work. No new package/migration/public contract unless admitted. Format/build, focused test, related tests then required gates.

OPERATOR. Only named authorized human runs real staging, device, signing or pilot action. Agent prepares synthetic scripts/checklists and verifies sanitized receipts. Before staging mutation verify origin, deployed image/commit, schema, isolated synthetic identity, rollback and authorization; before devices verify installed APK/split provenance from signed AAB (do not equate hashes). Before pilot verify all GO gates and approved consent, support, secure data handling; real participant records remain with operator outside agent/Git/chat; only approved aggregates. Scenario IDs and schema from current canonical source; sidecar binds input/artifact hash without modifying canonical JSON schema. NOT_APPLICABLE only with approved scope and runtime exclusion, no all-N/A PASS. Stop on safety, privacy or cross-account defect. Report each executed batch separately; incomplete set does not satisfy a gate.

**P0 · Wave 1b (local adapter) → 4 (publish) · Primer: DOTNET (adapter) + OPERATOR (staging publish) · Owners: backend content/Admin owner; teacher; D-03 operator · Planning estimate: bounded phases; canonical session/renewal applies for the adapter**

**Goal.** Approved questions become actually playable, not just JSON.

**Do.**
1. Phase 1: map the P07A schema to the actual authoring DTO/service path (subtopic IDs, translations, option IDs, publish state, version); no raw SQL. Artifact: field map + dry-run manifest.
2. Phase 2: local adapter on an isolated DB with a representative P07A fixture. Tests: re-import of the same payload creates no duplicates and keeps stable IDs; changed bytes under the same draft ID → new version or reject; correct option remapped; malformed/unapproved items rejected separately from TEST_ONLY fixture acceptance; partial failure recovers.
3. Phase 3: round-trip through the API: pre-answer payload hides correctness where required; correct/wrong synthetic submissions match the authored truth; retry has no duplicate side effects; no assessment item can appear.
4. Publish (operator only, after C1a): approved bytes/hash on the D-03 environment; record origin, backend/image/schema, content hash, generated IDs; verify ≥80 playable and coverage; rollback ready.

**Done when.** D2 = executed local round-trip with negative tests; D5/C1b/R-ENV only with the operator receipt.

**v8 binding safeguards (override earlier wording in this card):** Preparation can start on representative P07A fixture before teacher review. Local synthetic fixture carries explicit TEST_ONLY approval via existing test seam, never a real teacher signature or production acceptance bypass. Test draft/unapproved rejection separately. Stable import ID mapping, rollback/retry and publish state in isolated DB; no raw SQL or new production path absent owner admission. Staging publication only with real C1a and D-03, authorized synthetic smoke; if no provider host, preserve adapter/fixture and NOT_RUN. R-ENV requires actual >=80 approved playable identities and coverage, not just database row count. Separate runtime from approval metadata.

### P09B — Legacy offline/id-only settlement residual

BACKEND. Confirm repository SDK/test contract; restore only if required. DB qualification is a separate reusable receipt keyed to test host, provider, schema and non-secret config identity. Probe only for provider-required work if no valid receipt or cause changed; 28P01 means provider assertions NOT_RUN, not a product defect. Do not request passwords in chat, alter shared credentials or connect to production. Use authorized isolated local DB or exact-head hosted Database Validation if its executed job proves the same cases. Unit/fake contract tests may proceed without DB; never claim provider equivalence. For a mutation, use existing authenticated principal, contract-appropriate idempotency and transactional consistency; test repeat, conflict, cancellation, cross-account denial and partial failure as applicable. Do not mandate idempotency keys on unrelated read-only work. No new package/migration/public contract unless admitted. Format/build, focused test, related tests then required gates.

FLUTTER. Check current repo SDK pin, actual binary and generated-code prerequisites. Resolve locked dependencies; no lock churn unless authorized. Specify normal, negative and race cases before code; real test RED must fail on behavior, not setup. Test user-switch/logout during awaits, stale completion, route restore, offline ownership, 2x text/narrow viewport or semantics as relevant. Minimal owning-layer diff; no unrelated cleanup. Format/analyze changed files, nearest tests (canonical flags), relevant feature tests and required gates. Preserve displayable online vs locally playable distinction. Refresh only relevant refs before edit and delivery; no unapproved rebase/force push.

**P0 if in beta scope or affecting scoring/rewards, else P1 · Primer: DOTNET then FLUTTER (separate owners, versioned contract) · Planning estimate: bounded phases; canonical session/renewal applies**

**Goal.** Prove or repair the residual that #68 left open (79%, Needs validation), without new features.

**Inputs.** Online issued-version settlement is delivered (#66, #67); #68 retains the offline/id-only residual. Do not redo online V1→V2 tests. No parallel writes to settlement paths with P05A.

**Do.**
1. Phase 1: trace legacy id-only → cache → submit → settlement; decide whether the path is reachable in the beta build. Artifact: one-page contract (server-issued version/option identity vs local answer; no score or reward from ambiguous data).
2. Phase 2: one executable synthetic fixture for stale version, missing/invalid ID, retry, local/server disagreement; assert no wrong reward or progress mutation.
3. Phase 3: real RED → smallest repair in the owning repo; companion change only in the other owner's scope. Out of beta scope → runtime proof of unreachability (a hidden menu is not enough).

**Done when.** Verdict PROVEN_CLOSED / DEFECT_FIXED / DEFECT_REPRODUCED / EXCLUDED_WITH_RUNTIME_PROOF / NOT_RUN with executed test cases / assertions where exposed and both SHAs.

**v8 binding safeguards (override earlier wording in this card):** One repo writer per admitted phase; freeze contract and shared synthetic fixtures before companion changes. Do not assume an ID-only payload can recover original issued version: fail closed or use proven source contract. Test stale/missing version, duplicate retries, malformed identity, offline reconnect and user switch; verify no incorrect progress/reward, no silent loss of valid online flow. Exclusion must cover deep link/cache/sync/API paths relevant to beta; report partial proof separately. If reachable high-risk residual unresolved, block freeze.

Other 27 cards and detailed criteria: [existing mobile learning queue](https://github.com/ivanjovicic/Mathlearning-Mobile-App/blob/main/docs/prompt_queues/mobile_learning_value.md). Do not duplicate existing BE-PERF/CNT/Auth owners.
