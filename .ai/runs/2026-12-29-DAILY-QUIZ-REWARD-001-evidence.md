# DAILY-QUIZ-REWARD-001 Evidence

Evidence format: v2
Prompt ID: DAILY-QUIZ-REWARD-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: after 2026-12-29T21:23:51Z (approximate; after the cross-session approval)
Completed at UTC: after the final full-suite run (approximate)
Elapsed time: about 40m
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001 (report only a green full suite)
How this run avoids prior mistakes: red tests on real PostgreSQL before any product code; the full suite was run after the last code change, not before it.
Owner/hypothesis: The completing answer is granted in the shared settlement path QuizEndpoints.ProcessAnswerAttemptWithinTransactionAsync. Falsifier: if the parallel last-answer test grants twice, the serializable retry does not cover the race.
Files inspected: 14
Files changed: 10
Searches: 12
Validation runs: 8
Failed retries: 2

## Outcome
- The answer that completes a classic quiz session earns 10 coins, once per user per UTC day, whatever the score. No XP. No client claim.
- The grant is recorded in `economy_transactions` as `quiz_reward` with key `quiz_reward:<yyyy-MM-dd>` and operation id `quiz-session:<sessionId>`. Duplicates are skipped with `ON CONFLICT DO NOTHING` on Postgres.
- `POST /api/quiz/answer` returns `sessionReward { coins, coinsBalance }` only on the completing answer. A replay returns the same value and grants nothing.
- `GET /api/user/coins` returns `dailyQuizReward { coins, earnedToday }`.
- The 20-coin `daily:<date>` chest and its production row are unchanged.

## Red proof (before implementation)
- `DailyQuizRewardPostgresTests`: 10 of 10 failed on behaviour (5 missing `sessionReward`/`dailyQuizReward` keys, 4 wrong coin or row counts, 1 parallel 500).
- The 500 came from an identical keyed live request pair racing on the idempotency ledger. It reproduced on 90797c15 with no reward code present, so it is pre-existing. The test was moved to the offline path (no ledger row).

## Changed paths
- src/MathLearning.Application/Helpers/DailyQuizReward.cs (new: constants and key shapes)
- src/MathLearning.Application/DTOs/Quiz/SubmitAnswerResponse.cs (`SessionReward`, `QuizSessionRewardDto`)
- src/MathLearning.Api/Endpoints/QuizEndpoints.cs (grant, replay lookup, response wiring)
- src/MathLearning.Api/Endpoints/UserEndpoints.cs (`dailyQuizReward` on `/api/user/coins`)
- tests/MathLearning.Tests/Endpoints/DailyQuizRewardPostgresTests.cs (new: 10 PostgreSQL tests)
- docs/mobile_api_contract.md, docs/API_ENDPOINT_INVENTORY.md, docs/mobile_economy_api_contract.md, openapi.yaml

## Validation
Validation run: red focused: 10 failed, 0 passed (behaviour). | Focused after change (DailyQuizRewardPostgresTests): 10 passed. | Focused after Npgsql gate (DailyQuizRewardPostgresTests + OfflineBatchRelationalAtomicityTests): 12 passed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1 after the last code change: 1499 passed, 0 skipped, 0 failed, exit 0 (1489 baseline + 10).
Validation run: dotnet format whitespace (MathLearning.slnx, 5 changed code and test files): exit 2. All 21 findings are on lines not changed by this run (UserEndpoints.cs 509-531, QuizEndpoints.cs 161 and 1456); the two new files are clean.
Validation not run: CI (none, by rule); main; deploy; migration (none); production data (not touched); Flutter client (repository not in this container).

## Exceptions and learning
Mistakes observed: BACKEND-MISTAKE-VALIDATION-001 (first version gated raw SQL on IsRelational(); the SQLite atomicity tests exposed PostgreSQL-only SQL. Changed to IsNpgsql(); learning: gate provider-specific SQL on the provider it targets).
Test assumption corrected: the profile column defaults to 100 coins (HasDefaultValue), so tests use an explicit starting balance of 30 and assert deltas.
Pre-existing defect found, not fixed (out of scope): identical keyed live `/api/quiz/answer` requests racing on the idempotency ledger return INTERNAL_ERROR. The ledger duplicate fallback runs inside a transaction Postgres has already aborted.
Budget overrun: none recorded beyond the medium budget.
Waste: one identical-request red probe and a SQLite rerun, both needed to find the provider gate and the ledger race.
Missed: none.
Follow-up: owner decision on the idempotency ledger race above.
Residual risk: (1) offline and batch submits grant the reward but do not echo `sessionReward`; the client must read `/api/user/coins`. (2) The next-day test simulates yesterday's row because no clock is injected. (3) The Flutter client has not been checked against the new fields.
Documentation impact: updated docs/mobile_api_contract.md, docs/API_ENDPOINT_INVENTORY.md, docs/mobile_economy_api_contract.md, openapi.yaml.
Cross-repo impact: yes - the Flutter client may read `sessionReward` and `dailyQuizReward`; the field names are documented; the client is not verified here.

## Delivery
State: Needs merge
Branch/PR: preserve/server-daily-quiz-reward-<sha> (no PR)
Commit SHA: self
Completion %: 75
