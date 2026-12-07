# MathLearning Backend - AI Agent Rulebook

Last aligned: 2026-07-31
Owner: `backend-agent-system`

Current code, focused tests and executable tooling override stale prose. Resolve workflow-document conflicts through [`.ai/SOURCE_OF_TRUTH.md`](.ai/SOURCE_OF_TRUTH.md). Durable documentation ownership is defined by [`docs/DOCUMENTATION_SYSTEM.md`](docs/DOCUMENTATION_SYSTEM.md).

## 1. Start in under one minute

Start with [`.ai/README.md`](.ai/README.md). For a user-assigned bounded task, the request plus the task branch/PR is the owner; do not search queues or manufacture another prompt.

```powershell
python scripts/agent_run.py plan --area <area> --lane <lane> --budget <budget>
python scripts/agent_run.py start --prompt-id <ID> --queue user-assigned --area <area> --lane <lane> --budget <budget>
```

Read only:

1. exact request/owning row;
2. relevant section of this file;
3. target source and nearest focused test;
4. mapped required documentation from `python scripts/check_documentation_health.py --context <path>`;
5. mistake IDs selected by [`docs/ai/learning/MISTAKE_INDEX.json`](docs/ai/learning/MISTAKE_INDEX.json).

Open the full mistake ledger only to add/update a card. Use [`.ai/TOKEN_BUDGETS.md`](.ai/TOKEN_BUDGETS.md); every search answers one written question.

Before editing, know: outcome, authoritative owner, first hypothesis/falsifier, expected changed paths/limit, focused proof, stop trigger, documentation impact and delivery target.

## 2. No-wandering execution

```text
ASSIGN → PLAN → OWNER/HYPOTHESIS → PATCH → FOCUSED PROOF → DELIVER → CLOSE
```

- One run has one lane and one authoritative owner.
- A second subsystem or second falsified hypothesis ends implementation.
- Do not patch product code for a harness/docs/CI-infrastructure failure.
- Do not expand paths silently.
- `micro`/`low` known fixes spend at most half their budget before the first edit.
- Implementation + migration/bootstrap + broad docs/release review is not one run.
- More files than the selected budget requires a split, not a larger completion claim.

```text
local edit / commit / pushed branch / open PR != Done
focused proof + delivered commit + exact target verification + synchronized evidence = Done candidate
```

## 2A. Actionable blocker recovery and delivery

**Core rule:** Continue repairing actionable problems within the assigned owner/scope until the result is proved and delivered, or an actual external authority, required-proof, ownership or safety boundary prevents further work. Do not treat a failing command as permission to return only an analysis. Respect section 2's bounded hypothesis limits and `docs/AGENT_COMMAND_PLAYBOOK.md` timeouts/retry policy.

**First actions:** Inspect current remote `main`, existing PR/branch, worktree, unpublished edits and live claim ownership; resume the existing work before opening anything new. State one acceptance outcome, owned paths, falsifiable hypothesis and smallest executable proof.

Record **exact command, tested SHA, exit/timeout and failing assertion/log**; classify the blocker before editing:

| Cause | Required action |
| --- | --- |
| `PRODUCT` | Reproduce the owned defect and counterexample; fix minimally and rerun focused proof. |
| `TEST` | Prove a fixture/clock/provider/expectation defect; correct it without weakening valid assertions. |
| `FORMAT` | Format changed paths and rerun the format gate. |
| `DOCS` / `EVIDENCE` | Repair mapped documentation/metadata/v2 evidence against the existing validator; never fabricate results. |
| `CI` | Inspect exact-head run/job/step; distinguish advisory follow-up CI from hard branch requirements in section 13. |
| `TOOLCHAIN` | Fix an authorised project-local version/dependency/environment problem without bypassing security. |
| `OWNERSHIP` | Use the canonical remote claim and lease process, preserving existing work; no invented owner/takeover. |
| `REVIEW` | Resolve actionable feedback and respect required independent review; same-account AI COMMENT is not external approval. |
| `EXTERNAL` | Complete independent permitted work and preserve the existing branch/PR with exact missing proof/access, owner and next action. |

**Continue the bounded delivery:** repro → regression/negative proof → docs/evidence validation → commit → existing PR or authorised direct-main path → permitted merge/push → fresh-main SHA verification → synchronized evidence. Do not create a duplicate PR for a stale base, conflict, failed CI or malformed run log. Change the cause before retrying a timed-out command; a second independent subsystem requires a named handoff, not scope drift.

**Final response:** list actual files and PR/SHA, exact executed tests and pass/fail counts, skipped proof, exact-head CI, review, merge/main verification and evidence synchronization, plus one named external blocker if any. Green PR ≠ verified `main`. Never claim production, database, test or delivery proof that was not obtained.

## 3. Canonical workflow owners

| Area | Owner |
|---|---|
| Fast start/root proof | [`.ai/README.md`](.ai/README.md), `scripts/agent_run.py` |
| Rule ownership | [`.ai/SOURCE_OF_TRUTH.md`](.ai/SOURCE_OF_TRUTH.md) |
| Durable docs/manifest/registry | [`docs/DOCUMENTATION_SYSTEM.md`](docs/DOCUMENTATION_SYSTEM.md) |
| Time/read/search/edit limits | [`.ai/TOKEN_BUDGETS.md`](.ai/TOKEN_BUDGETS.md) |
| Validation | [`.ai/VALIDATION_SELECTOR.md`](.ai/VALIDATION_SELECTOR.md) |
| Formal prompt contract/admission | [`.ai/PROMPT_LINT_CHECKLIST.md`](.ai/PROMPT_LINT_CHECKLIST.md) |
| Command safety | [`docs/AGENT_COMMAND_PLAYBOOK.md`](docs/AGENT_COMMAND_PLAYBOOK.md) |
| Queue selection/states | [`docs/prompt_queues/README.md`](docs/prompt_queues/README.md), [`PROMPT_LIFECYCLE.md`](docs/prompt_queues/PROMPT_LIFECYCLE.md) |
| Compact evidence | [`.ai/RUN_LOG_TEMPLATE.md`](.ai/RUN_LOG_TEMPLATE.md), [`docs/AGENT_RUN_LOG_ENFORCEMENT.md`](docs/AGENT_RUN_LOG_ENFORCEMENT.md) |
| Mistake routing/details | [`MISTAKE_INDEX.json`](docs/ai/learning/MISTAKE_INDEX.json), [`MISTAKE_LEDGER.md`](docs/ai/learning/MISTAKE_LEDGER.md) |
| Periodic code analysis | [`docs/BACKEND_CODE_ANALYSIS_PLAYBOOK.md`](docs/BACKEND_CODE_ANALYSIS_PLAYBOOK.md), [`docs/prompt_queues/BACKEND-ANALYSIS-001-periodic-code-analysis.md`](docs/prompt_queues/BACKEND-ANALYSIS-001-periodic-code-analysis.md) |
| Test-first regression proof | [`docs/BUGFIX_PATTERN_GUARDRAILS.md`](docs/BUGFIX_PATTERN_GUARDRAILS.md), [`.ai/PROMPT_LINT_CHECKLIST.md`](.ai/PROMPT_LINT_CHECKLIST.md) |

Do not copy full mechanics into prompts. Formal v2/v3 construction applies only when creating or materially changing an active queue owner, not every ad-hoc task.

## 4. Documentation and repository integrity

- [`docs/DOCS_MANIFEST.json`](docs/DOCS_MANIFEST.json) registers durable documents and their source mappings.
- [`docs/DOCS_REGISTRY.md`](docs/DOCS_REGISTRY.md) is generated; never hand-edit it.
- Update the durable owner in the same PR when current behavior, contract, validation or workflow changes.
- Dated audits, prompts, queues and run logs are evidence/history, not architecture authority.
- Unresolved `<<<<<<<`, `=======` or `>>>>>>>` markers in durable docs are blocking corruption; recover intended content from current owners and Git history.
- Record exactly one documentation-impact decision: updated paths, specific no-impact reason, or named follow-up.

## 5. Repository role and architecture

This repo is the ASP.NET Core backend/API for the MathLearning Flutter app. It owns auth, profiles, progress, quiz/SRS/practice, Daily Run, economy, cosmetics, leaderboard, sync, health/logging/maintenance, EF Core persistence/migrations, authoritative settlement/idempotency and backend contract tests.

- `src/MathLearning.Api/Program.cs`: startup/middleware/endpoint mapping.
- `src/MathLearning.Api/Endpoints/`: HTTP ownership.
- `src/MathLearning.Application/` and `src/MathLearning.Infrastructure/`: services/business behavior.
- `src/MathLearning.Domain/`: entities/invariants.
- `src/MathLearning.Infrastructure/Persistance/`: DbContext/migrations.
- `tests/MathLearning.Tests/`: tests.

Endpoints authenticate, bind/validate, call the owner and project contract-shaped results. Do not make endpoints a second business-logic owner.

## 6. Auth and user scope

- Mobile writes use authenticated server user identity.
- Never trust request-body `userId` as authority.
- Route `userId` equals the authenticated user unless explicitly admin-only.
- Admin routes separate actor and target.
- Execute anonymous, correct-user, wrong-user and wrong-role proof when ownership changes.
- Test metadata alone is not runtime authorization proof.

## 7. Idempotency and settlement

Retryable mutations use stable operation identity, normally:

```text
userId + operationType + operationId/idempotencyKey
```

Existing strategies—shared `IdempotencyLedger`, `economy_transactions`, `cosmetics_idempotency_ledger`, Daily Run chest domain-table policy—remain authoritative.

Prove first, duplicate, conflict, failure/cancellation, cross-user isolation and transaction/provider behavior. Never add generic retry before exact replay and atomicity are proven.

## 8. Endpoint/mobile contract and cross-repo ownership

- Synchronize route changes with [`docs/API_ENDPOINT_INVENTORY.md`](docs/API_ENDPOINT_INVENTORY.md).
- Verify current Flutter payloads/prompts; do not invent them from memory.
- Contract evidence records both repository main SHAs, owning prompt/path and touched/deferred docs.
- Prefer an existing backend runtime owner. A Flutter blocker does not justify a duplicate backend prompt.
- When backend support is absent, create one precise backend handoff with explicit dependencies and link the Flutter owner to it.
- Prefer canonical routes; do not expand legacy aliases without compatibility ownership.

## 9. Database and migration safety

- Inspect current mappings/migrations/snapshot first.
- Unique indexes match exact auth/idempotency scope.
- Do not assume production auto-migrates.
- Provider-sensitive behavior requires PostgreSQL proof.
- Runtime prompt work starts with a focused failing regression test; preserve the red result, then require the green result and counterexample proof.
- Never weaken schema-from-zero to obtain green CI.
- Split runtime behavior, migration/bootstrap and operator/release review when they exceed one bounded owner.
- Destructive commands require explicit non-production target proof.

## 10. Jobs, cache and observability

- Claim/lease, retry/backoff, dead-letter and cancellation have one owner.
- Process-local state declares bounds, eviction and multi-replica semantics.
- Read endpoints do not hide expensive writes/rebuilds.
- Cache invalidation follows authoritative writes.
- Never log bodies, credentials, tokens or sensitive user data.

## 11. Validation

Use [`.ai/VALIDATION_SELECTOR.md`](.ai/VALIDATION_SELECTOR.md):

```text
reproducer/current contract
→ focused behavior and counterexample
→ provider/build/static proof required by the risk
→ changed docs/prompt/evidence checks
→ wider suite/CI only for a named wider risk
```

For docs/agent/evidence changes:

```powershell
python scripts/check_documentation_health.py --full-links
python scripts/validate_agent_evidence.py --changed-from <base-sha> --verify-git
python scripts/analyze_agent_runs.py --changed-from <base-sha> --fail-on-regression
python scripts/validate_agent_system.py
```

Do not let historical evidence debt block the current change. `Database Validation` skips docs/agent-tooling-only diffs and runs the full PostgreSQL suite for runtime/test/schema/build changes.

For recurring backend code analysis, use [`docs/BACKEND_CODE_ANALYSIS_PLAYBOOK.md`](docs/BACKEND_CODE_ANALYSIS_PLAYBOOK.md). It combines Roslyn analyzers, `dotnet format`, NuGet advisory checks, targeted `rg` review and the existing PostgreSQL coverage workflow. Run `BACKEND-ANALYSIS-001` every two weeks with one rotation focus; static findings must be routed as bounded prompts and never reported as runtime fixes without executable proof.

## 12. Compact evidence and learning

Every non-trivial task uses compact `Evidence format: v2`, preferably generated by `scripts/agent_run.py`.

Record numeric counts, exact validation, changed paths, outcome, exceptions/learning and delivery. Target 35–70 lines. Do not enumerate every inspected file or keep empty narrative sections.

`Commit SHA: self` is canonical and resolved by `validate_agent_evidence.py --verify-git`. Never create a second commit only to backfill the SHA.

Queue Done rows stay compact:

```text
Done <n>% — Run log: <path>; Validation: <result>; Residual risk: <one sentence>; Commit: self|<sha>
```

Details belong in the run log, not the queue table.

## 13. Delivery/final response

Use a bounded branch/PR for broad tooling/workflow/migration/high-risk runtime changes unless direct main is explicitly requested/permitted.

### Preserve unfinished work before a session can disappear

Applies to all agents, local/cloud/ephemeral sessions, direct requests and claimed tasks. Preservation is transport, not delivery, validation, claim release or permission to merge.

- Start/resume by checking the existing owner, base, branch, remote head and owned diff; reuse the same task/branch/session. Do not duplicate implementation merely because a session is idle, disconnected or rate-limited.
- Make a descriptive checkpoint commit after each coherent recoverable slice. In ephemeral sessions preserve useful changes within 30 minutes of the first edit and at most every 30 minutes while meaningful unpreserved work accumulates; shorter existing timeboxes take precedence. No empty/timer-only commits.
- Before long tests/builds, quota/context exhaustion, disconnect, timeout, handoff, restart, cleanup or workspace expiry, prioritize preservation. A clearly labeled WIP checkpoint with incomplete or red proof is allowed only on an isolated non-delivery task branch. Record actual PASS/FAIL/SKIPPED/NOT_RUN and next action; never mark it reviewed, merge-ready, certified or Done. This is a narrow preservation-only exception to the focused-proof-before-push rule below, never to delivery proof.
- Before publication inspect staged paths/diff, ownership/ancestry, secrets/private data and automatic Actions, PR synchronize, preview/deploy and cost triggers. Use an authorized private task branch, fast-forward without force. Batch checkpoints where pushes would consume avoidable CI; do not open/update a PR merely to save WIP, push WIP to main or bypass checks.
- If push is unsafe, unavailable, unauthorized or its side effects are unknown, preserve a verified Git bundle or complete patch (including owned untracked source files) in an authorized durable private location outside the ephemeral workspace. Verify recoverability and record location/checksum. A local-only commit in an ephemeral container is not durable. If no destination exists, report loss risk/blocker. Never expose credentials, learner/customer data, research participant data, database dumps, unrelated changes or generated binaries.
- Read back the full remote SHA or verify the private artifact. Record one compact checkpoint in the existing run log/handoff: task/owner, full base and checkpoint SHA, branch/session/worktree, remote SHA or verified private artifact location/checksum, owned paths, remaining edits, actual proof, CI/deploy impact or blocker, and one legal next action.
- Resume from that checkpoint, refresh volatile facts once, inspect divergence and preserve both histories. Rebuild only after recovery options are exhausted and ownership/authority permits. Normal proof, exact-head review, CI/merge authorization, delivery verification and canonical claim rules remain unchanged. No additional queue, ledger, claim, script, validator or formal approval is required merely to record a checkpoint or append a prompt to its canonical queue.

### Main delivery is mandatory; CI is not a delivery gate

Agents must **deliver to `origin/main` in the same run when focused proof, authority and branch protections permit**. Delivery means changes are committed and pushed to main directly or through a permitted merge. **Advisory** GitHub Actions and PostgreSQL CI may complete asynchronously; required checks, explicit no-merge restrictions and mandatory review remain hard gates.

```text
focused local proof passes
→ commit
→ push to origin/main (merge first when using a task branch)
→ record exact main SHA
→ close run / update PR metadata
→ CI runs asynchronously afterward
```

Rules:

1. **Do not wait for advisory CI when delivery is otherwise permitted.** Never bypass required status checks, branch protection, explicit no-merge decisions, security review or missing focused proof. Green CI alone does not establish main delivery.
2. **Never abandon completed work on a local branch or an unowned handoff.** If focused proof and authorization permit, merge/push to main; otherwise preserve the existing remote PR and exact non-Done external gate.
3. **Still run focused proof before push.** Local/unit/integration proof required by [`.ai/VALIDATION_SELECTOR.md`](.ai/VALIDATION_SELECTOR.md) is mandatory; skipping proof is not allowed just because CI will run later.
4. **Record CI honestly.** In the run log and final response, state `Validation: focused … pass; CI: pending|<url>|failure-<reason>`. Do not claim CI passed unless it did.
5. **CI failure after delivery** opens a new bounded fix owner; it does not undo the fact that the change is already on `main`.
6. **Cloud/user-assigned tasks:** reuse/open the scoped PR for traceability. Do not wait for *optional* PR checks when delivery is permitted; respect *required* checks, reviews and owner authorization.

Forbidden closure patterns:

```text
local edit / pushed branch / open PR != Done
waiting for CI != Done
Done candidate = focused proof + commit on origin/main + recorded SHA + synchronized evidence
```

Final response includes run log, mistakes, branch/PR/commit/merge SHA, files changed, validation executed/skipped, CI status (pending/pass/fail with link), exact `origin/main` SHA verification, completion state and residual owner. Do not claim Done/100% with failed focused proof, missing push to `main`, or material residual work.

## 14. Čišćenje diska (Windows radna mašina)

Okidači: (a) slobodno na `C:` < 10 GB pre ili posle zadatka (`Get-PSDrive C` ili `Get-CimInstance Win32_LogicalDisk`), ili (b) posle zadataka koji prave mnogo keša: build/test serije, `dotnet build/test`, Docker/Testcontainers runovi, pravljenje worktree-a.

Bezbedno za brisanje bez pitanja (regeneriše se):
- sadržaj `%TEMP%` stariji od 1 dana;
- NuGet HTTP/temp keš (`dotnet nuget locals http-cache --clear`, `dotnet nuget locals temp --clear`);
- Chrome/Edge/Brave cache folderi (ne profili ni kolačići);
- stare verzije u `%USERPROFILE%\.cache\puppeteer` i `ms-playwright` (najnovija ostaje);
- `bin/` i `obj/` u napuštenim worktree-ima i temp build folderima koje je agent sam napravio;
- Stremio keš i preuzeti ostaci instalera (npr. `chrome.7z`);
- Docker: samo `docker system prune` (bez `--volumes`); nikad ručno brisanje `.vhdx`.

Samo uz Ivanovo odobrenje: stare `codex-runtimes` verzije (najnovija ostaje), Android emulator slike, Office instalacija i fajlovi u `Documents`, worktree-i koji nisu agentovi ili imaju necommitovane izmene, Docker volumes.

Nikad: `Documents\Codex`, Cursor/Codex podešavanja, glavne radne kopije u `source\repos` i njihove necommitovane izmene, WSL, sistemski fajlovi Windowsa, git objekti i refs (bez `git gc --prune=now` na tuđim repo-ima).

Postupak:
- izmeri slobodan prostor pre i posle, briši samo putanje sa liste;
- ne prekidaj druge agente i ne briši keš procesa koji upravo radi;
- u izveštaju navedi koliko je prostora oslobođeno;
- ako disk pukne usred zadatka (`ENOSPC`, `No space left on device`), prvo očisti bezbednu listu pa ponovi korak; nikad ne menjaj glavno radno stablo kao zaobilaznicu.
