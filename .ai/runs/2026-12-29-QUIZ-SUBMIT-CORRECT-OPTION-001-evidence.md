# QUIZ-SUBMIT-CORRECT-OPTION-001 Evidence

Evidence format: v2
Prompt ID: QUIZ-SUBMIT-CORRECT-OPTION-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T19:18:00Z
Completed at UTC: 2026-12-29T19:28:00Z
Elapsed time: 10m 0s
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red HTTP proof on real PostgreSQL before the change; full suite and format gate run on the final tree; the previous branch lineage was checked before reusing 648b9b4.
Owner/hypothesis: The settled classic answer does not report the graded correct option id. Falsifier: a red HTTP test on the current tree must show no correctOptionId on a 200 answer response.
Files inspected: 14
Files changed: 5
Searches: 9
Validation runs: 8
Failed retries: 1

## Outcome
- A settled POST /api/quiz/answer returns nullable correctOptionId: the id of the single correct option that graded the answer, on live, legacy and idempotent replay responses. The field is omitted when null (open-answer questions and multiple-choice questions without exactly one correct option). Quiz start and question payloads do not carry it.

## Branch lineage
- 648b9b4 (quiz option shuffle + correctOptionId) is on claude/focused-clarke-3lyo9a and is not an ancestor of this branch. This change ports only the DTO field, the omit-when-null attribute and the grading helper. The option shuffle and domain changes from 648b9b4 are not included.

## Red proof (before the change)
- New HTTP tests: 3 of 5 failed with KeyNotFoundException on correctOptionId for wrong, correct and replay answers (200 OK returned without the field).
- Passed before the change by design: open-answer omission (field absent) and quiz start leak guard.

## Changed paths
- src/MathLearning.Application/DTOs/Quiz/SubmitAnswerResponse.cs (nullable CorrectOptionId, JsonIgnore when null)
- src/MathLearning.Api/Endpoints/QuizEndpoints.cs (BuildSubmitAnswerResponse passes ResolveGradedCorrectOptionId; helper mirrors EvaluateAnswerCorrectness)
- tests/MathLearning.Tests/Contracts/QuizSubmitCorrectOptionIdIntegrationTests.cs (new; wrong, correct, replay, open-answer omission, start leak guard)
- openapi.yaml (SubmitAnswerResponse.correctOptionId)
- docs/mobile_api_contract.md (settled correct option id section)

## Validation
Validation run: red focused run: 3 failed, 2 passed. | Focused after change (new tests, quiz, IssuedMathVisual, SubmitAnswer): 87 passed, 2 failed (PostgreSQL connection refused; cluster had stopped). | Rerun with PostgreSQL up (quiz, practice idempotency, MathVisual, SubmitAnswer): 97 passed, 1 skipped, 0 failed. | dotnet format verify on touched files: clean after whitespace fix in the new test file; 2 pre-existing findings in QuizEndpoints.cs outside the change hunk are untouched. | Full MathLearning.Tests on local PostgreSQL 16: 1449 passed, 14 skipped, 0 failed, exit 0 (total 1463).
Validation not run: CI (not run; push only to a preserve/ branch); main; deploy; migration (none, no schema change); Flutter client; mutation check of the JsonIgnore attribute.

## Exceptions and learning
Mistakes observed: none
Waste: the local PostgreSQL cluster stopped again between runs (environment, not product); the first filtered run failed with connection refused and was rerun after a restart.
Missed: none.
Follow-up: the option shuffle from 648b9b4 is not on this branch. Shuffle and correctOptionId should be decided together by the owner if both are wanted on the same candidate.
Residual risk: replays of answers settled before this change carry no correctOptionId; the field is absent for them, not null.
Documentation impact: openapi.yaml and docs/mobile_api_contract.md updated for the new response field.
Cross-repo impact: mobile client can read correctOptionId on answer responses; it must treat the field as optional.

## Delivery
State: Needs merge
Branch/PR: preserve/server-correct-option-<sha> (pushed on request; no PR; not merged; no deploy)
Commit SHA: self
Completion %: 75
