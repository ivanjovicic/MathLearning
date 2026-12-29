# DAILY-REWARD-DATE-WINDOW-001 Evidence

Evidence format: v2
Prompt ID: DAILY-REWARD-DATE-WINDOW-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T20:58:00Z (approximate; after the topic-order commit was pushed)
Completed at UTC: 2026-12-29T21:12:00Z
Elapsed time: about 14m
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red tests ran against the unchanged resolver first (5 of 10 failed on behaviour, not compile errors); fixtures were moved onto today's id only after the guard existed, so the fixture change is visible as a behaviour change; the format gate was run against the solution file that exists (MathLearning.slnx).
Owner/hypothesis: The daily reward id is accepted in any form (`daily:<any suffix>`, mixed case) and each distinct suffix mints a new reward key. Falsifier: with the resolver unchanged, a non-date slug and a two-days-ago date must be claimable; with the guard they must not.
Files inspected: 9
Files changed: 6
Searches: 11
Validation runs: 7
Failed retries: 1 (format gate pointed at MathLearning.sln; the solution is MathLearning.slnx)

## Outcome
- `daily:<id>` is accepted only when `<id>` is a real UTC calendar date in `yyyy-MM-dd` form that is today or yesterday (UTC). The prefix is lowercase and the digits are ASCII.
- Any other daily id is `unknown_reward` (409) on claim and `isEligible = false` on preview. Future days, days older than yesterday, non-date slugs, a different case and a different shape are all refused.
- Since one UTC day maps to one reward key, a day can be claimed only once through a distinct key. Daily Run previews (which carry a `transactionId`) take a separate path and are unchanged.

## Red proof (before the guard)
- 5 new tests in `EconomySettlementEndpointsIntegrationTests` (window claim x2, window preview x2, strict format) plus a yesterday-accepted boundary test.
- Result: 5 failed, 5 passed. The failures are behaviour: claims returned `OK` (expected `Conflict`), previews returned `IsEligible: True`, and `daily:lesson-complete` was accepted.

## Changed paths
- src/MathLearning.Infrastructure/Services/EconomyRewardCatalogService.cs (guard in `ResolveAsync`; strict regex; `IsAllowedDailyRewardId`)
- tests/MathLearning.Tests/Helpers/DailyRewardDates.cs (new; today and offset keys in UTC)
- tests/MathLearning.Tests/Endpoints/EconomySettlementEndpointsIntegrationTests.cs (6 new tests; fixtures moved from arbitrary slugs and 2026 dates to today's id)
- tests/MathLearning.Tests/Idempotency/EconomyOperationIdIdempotencyTests.cs (fixture id moved to today)
- tests/MathLearning.Tests/Contracts/MobileEconomyContractIntegrationTests.cs (day key is today)
- docs/mobile_economy_api_contract.md (window and strict format for `daily:<dayKey>`)

## Validation
Validation run: red focused: 5 failed, 5 passed (before the guard). | Focused after the guard (EconomySettlement, EconomyOperationId, MobileEconomyContract): 65 passed, 0 failed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1: 1488 passed, 0 skipped, 0 failed, exit 0. | dotnet format whitespace (MathLearning.slnx, 5 changed code/test files): exit 0, no findings.
Validation not run: CI (not run; push only to a preserve/ ref); main; deploy; migration (none; the guard runs in code, so the seeded `daily:` row and production data are unchanged); production data; Flutter client (its repository is not in this container, so the client's `daily:` id format is not verified here).

## Decisions taken without a further ask
- Window: today and yesterday (UTC). Tomorrow is refused, because accepting it would let a day's reward be claimed early. Ivan's wording "within one day of today" was read as this two-day window. A one-line change if he meant something else.
- The guard lives in the resolver, not in the seeded row or a migration. The production `daily:` row is unchanged and no schema change is needed.
- The strict format (lowercase `daily:`, `[0-9]` digits, a real calendar date) is what keeps the reward key unique per day.

## Exceptions and learning
Mistakes observed: none
Budget overrun: medium limits are 6 changed files. This run changed 6 files plus this run log (7 in total). The extra file is the shared date helper, used by four test files; recorded as is.
Waste: format gate first pointed at MathLearning.sln (does not exist). Retried with MathLearning.slnx.
Missed: none.
Follow-up: commit (a), the 10-coin daily quiz reward, is not started. Its spec ("Daily quiz reward" prompt) is not in this container or transcript. The contract currently documents 20 coins and 15 xp.
Residual risk: the client's `daily:` id format was not checked here. The contract's `daily:<dayKey>` (a date) is the only evidence. If the Flutter app sends another suffix, its claims will now be refused.
Documentation impact: updated docs/mobile_economy_api_contract.md (`daily:<dayKey>` rules). No openapi or endpoint-inventory row names the daily id.
Cross-repo impact: yes - Flutter client must send `daily:<yyyy-MM-dd>` for today or yesterday (UTC); not verified here.

## Delivery
State: Needs merge
Branch/PR: preserve/server-daily-date-window-<sha> (pushed on request; no PR; not merged; no deploy)
Commit SHA: self
Completion %: 75
