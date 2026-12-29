# QUIZUX11-CLASSIC-CORRECT-OPTION-BACKEND-001 Evidence

Evidence format: v2
Prompt ID: QUIZUX11-CLASSIC-CORRECT-OPTION-BACKEND-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T15:22:59Z
Completed at UTC: 2026-12-29T15:24:03Z
Elapsed time: 1m 4s
Relevant prior mistakes read: BACKEND-MISTAKE-EVIDENCE-001, BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-XREPO-001, BACKEND-MISTAKE-AUDIT-001
How this run avoids prior mistakes: apply BACKEND-MISTAKE-EVIDENCE-001; apply BACKEND-MISTAKE-VALIDATION-001; apply BACKEND-MISTAKE-XREPO-001; apply BACKEND-MISTAKE-AUDIT-001
Owner/hypothesis: Options are served in stored DB order (correct first), so position leaks the answer; fix by planning one shuffle per issued session, store it in the snapshot and sign it, and return CorrectOptionId only from submit.
Files inspected: 22
Files changed: 10
Searches: 15
Validation runs: 12
Failed retries: 2

## Outcome
- Local candidate on claude/focused-clarke-3lyo9a: start returns options in one shuffled issued order with no answer fields; submit (live and replay) returns the graded correctOptionId. Not merged to main (owner: local candidate only).

## Changed paths
- src/MathLearning.Domain/Entities/QuizSession.cs
- src/MathLearning.Application/DTOs/Quiz/SubmitAnswerResponse.cs
- src/MathLearning.Api/Services/IssuedMathVisualService.cs
- src/MathLearning.Api/Endpoints/QuizEndpoints.cs
- openapi.yaml
- docs/mobile_api_contract.md
- tests/MathLearning.Tests/Services/IssuedMathVisualServiceTests.cs
- tests/MathLearning.Tests/Contracts/QuizIssuedOptionOrderIntegrationTests.cs (new)
- tests/MathLearning.Tests/Domain/QuizSessionIssuedOptionOrderTests.cs (new)

## Validation
Validation run: Focused quiz set before change: 84 passed, 0 failed (SDK 10.0.116, net8.0 target). | Focused quiz set after change: 99 passed, 0 failed (84 baseline + 15 new). | Mutation checks: no shuffle and no correct id gave 5 expected failures; signing without the plan failed the visual verify test. Mutations reverted, zero markers left. | Full MathLearning.Tests: 1436 passed, 14 skipped, 13 failed; all 13 are Npgsql connection refused on 127.0.0.1:5432 (no PostgreSQL, Docker down). | dotnet format --verify-no-changes clean for changed domain, application and test files; API reports 2 pre-existing whitespace findings outside the changed hunks (QuizEndpoints.cs:165, :1333), left unchanged. | check_documentation_health.py --full-links: documents=30 failures=0; openapi.yaml parses.
Validation not run: PostgreSQL-backed provider tests (13 failing here; no database was available). | Flutter client sync: Flutter repo not attached in this session. | CI and main verification: local candidate only, nothing pushed to main.

## Exceptions and learning
Mistakes observed: none
Waste: Build with SDK 8.0.134 failed on two existing string.Split overloads before any change; installed SDK 10.0.116 (CI pins 8.0.x; environment difference, code not changed). One open-answer test assumed quiz start could issue open-answer questions; WherePlayable excludes them, so the test now issues the session directly. One background build was cut off and rerun in the foreground.
Missed: Budget medium exceeded: inspected 22>20, changed 10>6, searches 15>4. Completion capped at 75 accordingly; no split was taken.
Follow-up: Owner review of IDs 23, 24, 25, 30 (test questions) and 29 (no options); quiz start excludes any question without two options and exactly one correct option, so 29 cannot be issued as it stands. Option ids may follow DB insertion order, so the correct id can still show through id values at start; decide whether to remap ids per session. Offline bundle sends isCorrect per option; SRS and practice options stay in DB order; separate owners.
Residual risk: Submit reveals the correct option id on every settled attempt, including wrong ones; the explanation already does this on wrong attempts. Replays of answers settled before this change omit correctOptionId.
Documentation impact: Updated openapi.yaml (SubmitAnswerResponse.correctOptionId; QuizQuestionDto.options order) and docs/mobile_api_contract.md (option order, correctOptionId, replay). Manifest and registry unchanged.
Cross-repo impact: Flutter main not attached; backend base main 9acc4cf. The new field is additive and nullable; Flutter use deferred to the owner.

## Delivery
State: Needs merge
Branch/PR: claude/focused-clarke-3lyo9a (pushed, no PR, not merged to main)
Commit SHA: self
Completion %: 75
