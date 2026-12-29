# DAILY-QUIZ-REWARD-002 Evidence

Evidence format: v2
Prompt ID: DAILY-QUIZ-REWARD-002
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: after 2026-12-29T21:53:30Z (approximate; after the amount change and the new plan)
Completed at UTC: after the final full-suite run (approximate)
Elapsed time: about 35m
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001 (report only a green full suite)
How this run avoids prior mistakes: red tests on real PostgreSQL before the product change; the full suite ran once, after the last code change.
Owner/hypothesis: The amount is 20 coins and a session must have at least 5 questions. Falsifier: a 4-question session that completes still grants, or a 5-question session does not grant 20.
Files inspected: 12
Files changed: 7
Searches: 10
Validation runs: 6
Failed retries: 0

## Outcome
- The daily quiz reward is 20 coins (was 10), granted once per UTC day for the first completed classic quiz session of at least 5 questions.
- A completed quiz shorter than 5 questions earns nothing and does not use up the day's reward.
- Contract docs: the chest `daily:<date>` is documented as 10 coins and 15 XP. No code change to the chest, no migration. The production row was changed by Ivan and is not touched here.

## Red proof (before the change)
- 11 of 11 reward tests failed on the new expectations (20 coins, balance 50, and a 4-question quiz that still carried `sessionReward`).

## Changed paths
- src/MathLearning.Application/Helpers/DailyQuizReward.cs (Coins 20, MinimumQuestions 5)
- src/MathLearning.Api/Endpoints/QuizEndpoints.cs (minimum-question check)
- tests/MathLearning.Tests/Endpoints/DailyQuizRewardPostgresTests.cs (20 coins; five-question sessions; new fewer-than-five test)
- docs/mobile_api_contract.md, docs/mobile_economy_api_contract.md, openapi.yaml

## Validation
Validation run: red focused: 11 failed, 0 passed. | Focused after change (DailyQuizRewardPostgresTests + OfflineBatchRelationalAtomicityTests): 13 passed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1: 1500 passed, 0 skipped, 0 failed, exit 0. | dotnet format whitespace (MathLearning.slnx, 3 changed code and test files): exit 2, 2 findings, both pre-existing lines not in this change (QuizEndpoints.cs 161 and 1456).
Validation not run: CI (none, by rule); main; deploy (gate A not passed); migration (none); production data (not touched); Flutter client (repository not in this container).

## Exceptions and learning
Mistakes observed: none
Budget overrun: none
Waste: none
Missed: the seeded code default for the chest (EconomyRewardDefinitionConfiguration, DailyGrantRuleJson) still says 20 coins for fresh databases. Ivan asked for a doc-only change with no migration, so it was left as is. Production reads the database row, not this seed.
Follow-up: owner decision on the code seed (needs a migration to change, so it waits for a later change).
Residual risk: (1) a fresh database built from migrations will grant the chest 20 coins until the seed changes. (2) The next-day test still simulates yesterday's row, since no clock is injected.
Documentation impact: updated docs/mobile_api_contract.md, docs/mobile_economy_api_contract.md, openapi.yaml.
Cross-repo impact: yes - the Flutter client shows `dailyQuizReward.coins` (now 20) and must not hard-code 10.

## Delivery
State: Needs merge
Branch/PR: preserve/server-daily-quiz-reward-<sha> (pushed to preserve/ only; no merge, no deploy, no PR)
Commit SHA: self
Completion %: 75
