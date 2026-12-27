# ML-GROUP-B-03-PROGRESS-CONTRACT Evidence

Evidence format: v2
Prompt ID: ML-GROUP-B-03-PROGRESS-CONTRACT
Queue: user-assigned
Agent/tool: unknown-not-exposed
Model provider: unknown-not-exposed
Model name/id: unknown-not-exposed
Client/IDE: unknown-not-exposed
Run mode: tests
Token budget: medium
Started at UTC: 2026-12-26T21:26:58Z
Completed at UTC: 2026-12-26
Elapsed time: not recorded
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-XREPO-001, BACKEND-MISTAKE-AUDIT-001
How this run avoids prior mistakes: exact mobile source and backend base are recorded; provider and test substitutions are explicit.
Owner/hypothesis: progress sync HTTP contract; the current mobile payload lacks required device and settled references.
Files changed: 5
Validation runs: 13
Failed retries: 8

Files inspected: 18

Searches: 4

## Outcome
- Confirmed mobile request rejection at the real progress sync endpoint. Server-shaped requests exercise persisted daily completion and replay.

## Changed paths
- `tests/MathLearning.Tests/Endpoints/MobileProgressContractProbeTests.cs`
- `tests/MathLearning.Tests/Helpers/ProgressSqliteWebApplicationFactory.cs`
- `tests/MathLearning.Tests/Fixtures/progress_mobile_capture.json` and `progress_mobile_capture_test.dart`
- `.ai/runs/2026-12-26-ML-GROUP-B-03-PROGRESS-CONTRACT-evidence.md`

## Validation
Backend base `e5b512cca8e4d483514b58372536ea2eeb0f4156`; mobile PR #1058 head `3aa61c6ded2372bd93aea1097e7932059b1f88cf`.
Mobile capture: Flutter test 1/1 passed; captured JSON matches the fixture after line-ending normalization.
The capture test is stored beside the JSON. Copy it to `test/contract/progress_backend_capture_test.dart` in a separate mobile checkout at the recorded SHA, set `PROGRESS_CONTRACT_CAPTURE` to an output path, and run `flutter test --no-pub` on that test.
Subsequent mobile PR head `9cfa59715d1890c6189a6604d7e5bcf9f40edd06` was inspected. The serializer, event model and offline manager blobs are unchanged; the progress request-body construction is identical. The executable capture remains the run at `3aa61c6`, with source equivalence checked for these inputs.
HTTP proof: 18/18 passed, zero skipped, using a temporary .NET test project linking the exact test and helper sources in this PR. The test host executes the real endpoint against a named memory-only SQLite database.
The linked-source run reused unchanged backend binaries and reference assemblies built from the recorded backend base. The test sources were freshly compiled. Run `dotnet test tests/MathLearning.Tests/MathLearning.Tests.csproj --filter FullyQualifiedName~MobileProgressContractProbeTests` for the normal repository project.
The full project build hit the local 120-second idle watchdog; the focused linked-source proof passed. Normal project/CI compilation remains to be confirmed.

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001
Waste: the full local test project exceeded the idle watchdog. No passing test was inferred from compilation.
Missed: PostgreSQL concurrency, real bearer-token validation, and actual cosmetic grants were not tested.
Follow-up: backend and mobile owners must agree a versioned receipt and durable settled-reference mapping before rollout.
Residual risk: the mobile capture is rejected; server-shaped tests do not establish successful mobile end-to-end settlement.
Documentation impact: no runtime or API schema changes; existing endpoint inventory remains accurate.
Cross-repo impact: no changes to PR #1058. The separate mobile source must retain pending events until server acknowledgement is defined.

## Scope of assertions

- Captured mobile JSON returns 400 `progress_sync_device_required` with no daily or ledger writes.
- Server-shaped requests use synthetic pre-settled quiz evidence. Lost response is injected after the server responds, then the identical request is retried.
- Two registered devices with their own evidence complete one day once. The SQLite rows, profile streak and reward invocation count are checked.
- Foreign, missing and malformed identifiers are rejected. Invalid evidence rejects the entire batch; no per-event acknowledgement is returned.
- The test authentication handler supplies synthetic identities. Cosmetic processing is a recording stub, so actual grants are outside this proof.
- SQLite is not PostgreSQL. Production deployment revision, real mobile networking and multi-replica behavior remain unverified.

## Delivery
State: Needs merge
Branch/PR: `codex/ml-group-b03-progress-relational`
Commit SHA: self
Completion %: 90
