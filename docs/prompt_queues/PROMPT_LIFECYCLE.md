# Backend Prompt Lifecycle

Last aligned: 2026-07-31
Owner: `backend-agent-system`

## Direct prompt intake — owner decision 2026-12-04

Adding a prompt is planning, not claiming, implementing, validating or completing a task. When the user requests new prompts, agents (including GitHub connectors) may write them directly into the existing canonical queue Markdown file, and a linked prompt file/index only when the existing format requires it. No new workflow, wrapper script or separate intake artifact is required.

Minimal procedure:
1. Read the latest target queue and relevant active entries; check for duplicate ID or overlapping intent.
2. Add the unique ID, bounded objective/scope, acceptance and dependencies, using the existing compact format and required prompt fields.
3. Save the smallest additive documentation change. Direct GitHub file editing or ordinary Git is sufficient; direct main is permitted for intake-only changes where branch protections allow it. If rejected, use the smallest docs-only PR without bypassing required checks. Verify the resulting file/commit remotely.

No claim, reservation, lease, worktree, selector/doctor, local script, full governance sweep, application build/test, separate run receipt or evidence report is a prerequisite merely to record a new prompt. A concise commit message and remote readback are enough for intake; report checks as not run when not executed. Do not wait for advisory CI. Required hosted checks and branch protections still apply.

Use `Investigation`, `Blocked` or `Ready after <ID>` when appropriate; use `Ready` only for a bounded, admitted, dependency-complete and collision-safe item.

This narrow exception takes precedence over general queue execution, admission, delivery/evidence and local-validation procedure requirements **for additive intake only**. Admission/claim-time safety remains mandatory before executable work. Do not use intake to edit existing ownership/status, steal claims, mark work Done, change runtime code, bypass mandatory CI/review, merge unrelated PRs or authorize deployment. Existing rules apply to all those actions. Multiple independent prompts may be added in one edit.

## Two entry paths

### User-assigned bounded work

The user request plus the task branch/PR is the owner. Do not search all queues, create a duplicate prompt or run admission ceremony. Use `Queue: user-assigned`, record the bounded packet and proceed.

### Formal queue work

Use the router, deduplicate, admit/claim, implement, validate, deliver and archive.

```text
DISCOVER → DEDUPLICATE → ADMIT → CLAIM → PLAN → PATCH/PROVE → DELIVER → VERIFY → ARCHIVE/HANDOFF
```

## Canonical states

| State | Claimable | Meaning |
|---|---:|---|
| `Investigation` | no | Finite question before safe implementation. |
| `Blocked` | no | Named dependency/authority/proof unavailable. |
| `Ready after <ID>` | no | Admitted but prerequisite not delivered. |
| `Ready` | yes | One bounded owner, no visible collision. |
| `In progress` | no | Explicit branch/PR owns the row/paths. |
| `Needs validation` | no | Implementation exists; required proof missing/failed. |
| `Needs evidence sync` | no | Delivery exists; evidence/status incomplete. |
| `Needs merge` | no | Validated branch not in target branch. |
| `Needs handoff` | no | Work needs a named different repository/environment/authority owner. |
| `Done` | no | Proof, delivery and compact evidence synchronized. |
| `Archived` | no | Completed/superseded history. |

Code written, tests added, PR open or CI queued are not Done.

## Source order and archive override

Use this order:

1. current `main` code/tests/tooling;
2. current router and owning row;
3. dated completed archive and main-verified evidence;
4. visible branch/PR ownership;
5. old queue prose and audits as history.

A completed archive or exact delivered evidence overrides stale historical `Ready` text. Do not reopen a completed ID; create a new residual ID with narrower evidence and dependencies.

## Fast claim/collision check

For a queue task check only:

1. owning row and linked prompt;
2. current code/test owner;
3. visible branch/PR for the same ID/paths;
4. completed evidence for duplicate/residual verdict.

Do not scan every historical queue. `MISTAKE_INDEX.json` selects relevant process cards.

## Cross-repository handoff

Before creating backend work from a Flutter blocker:

1. record backend and Flutter `main` SHAs;
2. identify the exact Flutter prompt/path and required backend behavior;
3. search current backend runtime owners and active/done evidence;
4. link the Flutter owner to the existing backend owner when coverage exists;
5. create a new backend prompt only for a proven uncovered behavior.

A cross-repo prompt names contract fields, duplicate/conflict/timeout semantics, both repositories' owners and the synchronization decision. It never contains Flutter commands or edits Flutter paths.

## Scope and split

One task has one lane, one authoritative writer and one bounded proof. Split when:

- runtime + migration/bootstrap + broad release/docs review;
- second subsystem/authoritative owner;
- more changed files/searches than budget;
- second hypothesis is falsified;
- full CI repair becomes separate from the target fix.

## Validation and delivery

Use [`.ai/VALIDATION_SELECTOR.md`](../../.ai/VALIDATION_SELECTOR.md). Changed queue/evidence checks:

```powershell
python scripts/validate_agent_prompt.py --changed-from <base-sha>
python scripts/validate_agent_evidence.py --changed-from <base-sha> --verify-git
python scripts/analyze_agent_runs.py --changed-from <base-sha> --fail-on-regression
python scripts/check_documentation_health.py --full-links
```

**Delivery policy:** complete bounded work by pushing to `origin/main` in the same run after focused proof. Do **not** wait for CI, PR checks, or `Database Validation` completion before merge/push. CI failures discovered afterward become a separate bounded owner; they do not retroactively block delivery that already reached `main`.

For direct main, record main SHA. For PR delivery, record PR, head SHA, targeted checks, merge SHA and main verification. PR/CI status is recorded as pending/pass/fail; it is not a substitute for `origin/main` SHA proof.

## Compact closure

Before Done:

- target and counterexample proof executed;
- runtime prompt has pre-change failing proof and post-change passing proof, or a documented exception with a named unblock owner;
- required provider/CI proof executed or honest non-Done state used;
- no collision/scope breach above 79%;
- compact v2 log closed;
- queue row uses the compact tail;
- material residual work has one owner;
- archive/router and durable docs agree.

```text
Done <n>% — Run log: <path>; Validation: <result>; Residual risk: <sentence>; Commit: self|<sha>
```

Archive completed rows without copying full evidence into the queue.
