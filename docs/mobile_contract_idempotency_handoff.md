# Mobile contract idempotency handoff

Backend verification checklist for mobile idempotent mutations.  
Canonical mobile contract: `ivanjovicic/Mathlearning-Mobile-App/docs/mobile_api_contract.md`

## Scope

```text
userId (bearer token) + operationType + operationId/idempotencyKey
```

## Shared ledger (`idempotency_ledger`)

Reusable service: `IIdempotencyLedgerService` / `IdempotencyLedgerService`.

| Column | Purpose |
|---|---|
| `user_id` | From auth context only |
| `operation_type` | e.g. `quiz_answer`, `srs_update` |
| `operation_id`, `idempotency_key` | Client keys (may be identical) |
| `payload_hash` | SHA-256 of canonical idempotency payload |
| `result_json` | Stored success body |
| `status` | `pending` / `completed` / `failed` |

## Verified endpoints

### Sync device registration and credential replacement

`POST /api/devices/register` creates a device once. An active duplicate returns
409 without rotating its credential. An explicitly authorized replacement uses
`POST /api/devices/credential/replace` with the owner's expected credential version.
See [the mobile API contract](mobile_api_contract.md#sync-device-lifecycle) for
wire examples, revocation and retry rules.

### `POST /api/quiz/answer` (`quiz_answer`)

- Keys optional for legacy clients; when either key is sent, both resolve (single key duplicated).
- Hash: `quizId`, `questionId`, `answer`, `timeSpentSeconds`.
- Tests: `tests/MathLearning.Tests/Idempotency/QuizAnswerIdempotencyTests.cs`.

### `POST /api/quiz/srs/update` (`srs_update`)

- Reuses shared `idempotency_ledger` via `IIdempotencyLedgerService`.
- Hash: `questionId`, `isCorrect`, `timeMs`.
- Tests: `tests/MathLearning.Tests/Idempotency/SrsUpdateIdempotencyTests.cs`.

### `POST /api/daily-run/chest/claim` (`daily_run_chest_claim`) — Policy B

Domain-table idempotency (not shared ledger). See `DailyRunChestClaimIdempotency.cs`.

- Authority: `daily_run_chest_claims` unique on `(userId, transactionId)` and `(userId, day)`.
- Duplicate `transactionId` or already-claimed `day` → `200` + `alreadyClaimed: true`.
- Same `transactionId`, different request `date` → replay original claim (transaction anchor), not `409`.
- Concurrent claims: per-user/day lock + DB uniqueness.
- Tests: `DailyRunChestClaimIdempotencyTests.cs`.

### Economy mutations (`economy_transactions`)

- `operationId` wired through `EconomyEndpointHelpers.TryBeginAsync` → `EconomyTransactionService`.
- Fallback: `operationId` → `transactionId` → `idempotencyKey`.
- Pending ownership uses a five-minute durable lease (`OwnerToken`, `LeaseExpiresAtUtc`, `AttemptCount`).
- A stale pending row is taken over by one conditional database update; the previous request cannot complete it after ownership changes.
- Completion/failure clears the lease, while exact replay and payload-conflict behavior remains unchanged.
- Tests: `EconomyOperationIdIdempotencyTests.cs`.

### Cosmetics mutations (`cosmetics_idempotency_ledger`)

- Mutation responses load `inventory` after `SaveChanges` so newly granted items appear without a follow-up GET.
- Item claim binds `sourceEvent` for idempotency hash (not metadata-only).
- Pending ownership uses the same five-minute durable lease/takeover contract as economy mutations.
- Tests: `CosmeticsMutationResponseTests.cs`.

### Adaptive session start (`adaptive_session_start`)

- Keys: `operationId` + `idempotencyKey` are replay-safe when present; legacy no-key requests stay accepted but explicitly non-retryable.
- Hash: normalized start payload after removing `operationId` and `idempotencyKey` from the JSON body.
- Response replay source: completed `AdaptiveSessionDto` snapshot stored in `idempotency_ledger.result_json`.
- Tests: `AdaptiveSessionStartIdempotencyTests.cs`.

## Next P1

- Mobile storage/guest verification (P1-MOB-01).
