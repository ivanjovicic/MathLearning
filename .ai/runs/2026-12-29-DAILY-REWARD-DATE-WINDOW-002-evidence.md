# DAILY-REWARD-DATE-WINDOW-002 Evidence

Evidence format: v2
Prompt ID: DAILY-REWARD-DATE-WINDOW-002
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: low
Started at UTC: 2026-12-29T21:24:00Z (approximate; after the review note on e6802c6)
Completed at UTC: 2026-12-29T21:45:00Z
Elapsed time: about 21m (includes one full-suite rerun after a local PostgreSQL restart)
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red test first (tomorrow's id is refused by the unchanged guard); the full suite was rerun after PostgreSQL was found down, so no result is taken from a run with a stopped database.
Owner/hypothesis: The app sends the phone's local date, which is one day ahead of UTC just after midnight in Serbia, so tomorrow's UTC id must be accepted. Falsifier: with the old guard, `daily:<UTC tomorrow>` is refused.
Files inspected: 3
Files changed: 4
Searches: 4
Validation runs: 6
Failed retries: 1 (full suite: 60 PostgreSQL connection-refused failures after the server stopped mid-run; rerun clean)

## Outcome
- `daily:<yyyy-MM-dd>` is accepted for yesterday, today and tomorrow (UTC). Older or later dates, a different shape or case are still refused.
- The 20-coin `daily:` chest and its production row are unchanged.

## Red proof (before the change)
- New `RewardClaim_DailyTomorrow_IsAccepted`: failed (expected OK, actual Conflict). The other 10 window tests passed (outside-window offsets moved to +2).

## Changed paths
- src/MathLearning.Infrastructure/Services/EconomyRewardCatalogService.cs (window: yesterday through tomorrow)
- tests/MathLearning.Tests/Endpoints/EconomySettlementEndpointsIntegrationTests.cs (tomorrow accepted; offsets -2 and +2 refused)
- tests/MathLearning.Tests/Helpers/DailyRewardDates.cs (comment)
- docs/mobile_economy_api_contract.md (window)

## Validation
Validation run: red focused: 1 failed, 10 passed. | Focused after change (EconomySettlement, EconomyOperationId, MobileEconomyContract): 66 passed, 0 failed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1: 1489 passed, 0 skipped, 0 failed, exit 0. | dotnet format whitespace (MathLearning.slnx, 3 changed code/test files): exit 0.
Validation not run: CI (none; push only to a preserve/ ref); main; deploy; migration (none); production data; Flutter client.

## Exceptions and learning
Mistakes observed: none
Budget overrun: none (4 files including the run log, against low).
Waste: first full-suite run lost to PostgreSQL stopping mid-run (60 connection failures); rerun after restart.
Missed: none.
Follow-up: none for the window.
Residual risk: the window is calendar-based on UTC at request time. Requests from the app near UTC midnight may see a date that is one day out; the two-day span covers the local-date case described in the review.
Documentation impact: updated docs/mobile_economy_api_contract.md.
Cross-repo impact: yes - Flutter client sends its local date; the window accepts yesterday through tomorrow UTC.

## Delivery
State: Needs merge
Branch/PR: preserve/server-daily-date-window-<sha> (pushed on request; no PR; not merged; no deploy)
Commit SHA: self
Completion %: 100
