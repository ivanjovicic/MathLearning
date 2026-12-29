# TOPIC-UNLOCK-ORDER-001 Evidence

Evidence format: v2
Prompt ID: TOPIC-UNLOCK-ORDER-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T20:18:30Z (approximate; started right after the privacy commit)
Completed at UTC: 2026-12-29T20:27:00Z
Elapsed time: 8m 30s
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red tests before the change (stub order method and the new DTO fields compiled first, so the red is an assertion failure, not a compile error); full suite on PostgreSQL after the change, because the production order is loaded by the whole test host; the format gate was mapped to changed hunks.
Owner/hypothesis: Topics unlock by id order, so the pupil-facing order cannot be changed without a code change. Falsifier: with the order set to the later-created topic first, the earlier topic must be open and the later one locked on the unchanged code.
Files inspected: 22
Files changed: 12
Searches: 9
Validation runs: 5
Failed retries: 0

## Outcome
- Topics unlock in `Progress:TopicOrder` (production `[3, 1, 2, 4]`). Topics not listed follow by id; ids that do not exist are ignored.
- The first topic in the order is open. The next opens at 60% accuracy on the previous playable topic (unchanged threshold, now in the configured order).
- A topic in which the pupil has any answer stays open even when its gate is not passed.
- A locked topic carries `unlockAfterTopicName` (the gate topic) and `unlockAccuracy` (60). Unlocked topics carry neither. The subtopic read uses the same order and the same own-answer rule.

## Red proof (before the change)
- New `TopicUnlockOrderIntegrationTests` (4) and `TopicProgressRulesTests` (4), with the stub order method and new DTO fields compiled first.
- Result: 8 of 8 new tests failed for behaviour (assertions on unlock values and first-topic position; the 4 unit tests threw NotImplementedException). The 2 existing `TopicProgressEndpointTests` passed.

## Changed paths
- src/MathLearning.Api/Services/TopicProgressRules.cs (new; `ITopicProgressOrder`, `ConfiguredTopicProgressOrder`, `TopicProgressRules.Order`, `UnlockAccuracy`)
- src/MathLearning.Api/Endpoints/ProgressEndpoints.cs (topics and subtopics use the order; own-answer rule; lock-reason fields)
- src/MathLearning.Api/Startup/ServiceRegistrationExtensions.cs (registers the order provider)
- src/MathLearning.Api/appsettings.json (`Progress:TopicOrder` = `[3, 1, 2, 4]`)
- src/MathLearning.Application/DTOs/Progress/TopicProgressDto.cs (optional `UnlockAfterTopicName`, `UnlockAccuracy`)
- tests/MathLearning.Tests/Endpoints/TopicUnlockOrderIntegrationTests.cs (new; 4 tests)
- tests/MathLearning.Tests/Services/TopicProgressRulesTests.cs (new; 4 tests)
- tests/MathLearning.Tests/Helpers/MutableTopicProgressOrder.cs (new; test double)
- docs/mobile_api_contract.md (unlock order and lock-reason fields)
- openapi.yaml (`TopicProgressDto` lock-reason fields)
- docs/API_ENDPOINT_INVENTORY.md (topic progress row)

## Validation
Validation run: red focused run: 8 failed, 2 passed. | Focused after change (topic unlock order, topic rules, existing topic progress): 10 passed, 0 failed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1: 1482 passed, 0 skipped, 0 failed, exit 0. | dotnet format whitespace verify on the 7 touched code and test files: 0 findings.
Validation not run: CI (not run; push only to a preserve/ ref); main; deploy; migration (none, no schema change); production data (the order is configuration only; no question or topic row changed); Flutter client.

## Decisions taken without a further ask
- `UnlockAccuracy` is 60 (the existing threshold) and is returned only when locked by progress.
- The own-answer rule applies to the topic's own attempts (`UserQuestionStats.Attempts > 0`), in both the topic and subtopic reads.
- The configured order is read once at startup (`ITopicProgressOrder` singleton). A config change needs a restart.

## Exceptions and learning
Mistakes observed: none
Budget overrun: medium limits are 6 changed files and 4 searches; this run changed 12 files, counting the run log. Recorded as is, Completion capped at 75; the change is one bounded owner (topic progress) with docs, so it stays one run.
Waste: none recorded.
Missed: none.
Follow-up: the question-data fix (the two items in the wrong topic) and the daily reward remain unapproved and were not started. The production order value is taken from Ivan's note; confirm topic ids 1, 2, 3 match production before deploy.
Residual risk: the own-answer rule keeps a topic open once any answer exists, so a pupil can skip a gate by answering one question in a later topic. This follows the note and is a product decision.
Documentation impact: docs/mobile_api_contract.md, openapi.yaml, docs/API_ENDPOINT_INVENTORY.md updated.
Cross-repo impact: mobile clients receive two optional fields on topic progress; they must treat them as optional.

## Delivery
State: Needs merge
Branch/PR: preserve/server-privacy-topic-order-<sha> (pushed on request; no PR; not merged; no deploy)
Commit SHA: self
Completion %: 75
