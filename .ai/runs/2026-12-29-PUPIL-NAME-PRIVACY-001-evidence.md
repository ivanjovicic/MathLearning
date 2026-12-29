# PUPIL-NAME-PRIVACY-001 Evidence

Evidence format: v2
Prompt ID: PUPIL-NAME-PRIVACY-001
Queue: user-assigned
Agent/tool: claude-code
Model provider: anthropic
Model name/id: withheld (repository policy)
Client/IDE: claude-code-remote
Run mode: known-fix
Token budget: medium
Started at UTC: 2026-12-29T20:04:21Z
Completed at UTC: 2026-12-29T20:18:23Z
Elapsed time: 14m 2s
Relevant prior mistakes read: BACKEND-MISTAKE-VALIDATION-001, BACKEND-MISTAKE-EVIDENCE-001
How this run avoids prior mistakes: red HTTP tests on real PostgreSQL before the change; the real DB-backed leaderboard service is used in the tests, not the Redis mock; the format gate was mapped to changed hunks so pre-existing findings were not reformatted.
Owner/hypothesis: Other pupils receive DisplayName on leaderboard, friends, search and public-profile surfaces. Falsifier: a red HTTP test with DisplayName "Real Name" and nickname "nick" must show the real name on those surfaces before the change.
Files inspected: 16
Files changed: 12
Searches: 14
Validation runs: 9
Failed retries: 3

## Outcome
- Other pupils see the nickname (`UserProfile.Username`) only, in leaderboard (global, friends, student, DB-backed Redis path), search and public-profile `displayName` fields. An empty nickname or one equal to the user id shows `Učenik`; a user id is never shown as a name.
- The caller's own `GET /api/users/profile`, `PUT /api/users/profile` and `GET /api/users/stats` keep `displayName`.
- Search matches the nickname only and excludes pupils who opted out.
- `leaderboardOptIn` (default true) is returned on the own profile and accepted by `PUT /api/users/profile`. An opt-out removes the pupil from leaderboards, friends and search on the next request.

## Red proof (before the change)
- New `PupilNamePrivacyIntegrationTests`: 4 of 4 failed (real DisplayName returned on leaderboard, friends, search and public profile; `leaderboardOptIn` missing on own profile; user id fallback not applied).

## Changed paths
- src/MathLearning.Application/Helpers/PublicPupilName.cs (new; nickname or `Učenik`)
- src/MathLearning.Application/DTOs/Auth/TokenDtos.cs (`UserProfileDto.LeaderboardOptIn`, default true)
- src/MathLearning.Api/Endpoints/LeaderboardEndpoints.cs (`LoadPupilsAsync`; opted-out rows dropped at read time; nickname names)
- src/MathLearning.Api/Endpoints/UserEndpoints.cs (search by nickname and opt-in; public profile nickname; `leaderboardOptIn` on GET/PUT/stats; PUT saves when either field changes)
- src/MathLearning.Infrastructure/Services/Leaderboard/DbBackedRedisLeaderboardService.cs (projection carries Username only)
- src/MathLearning.Infrastructure/Services/Performance/CompiledQueries.cs (global leaderboard row carries Username only)
- src/MathLearning.Infrastructure/Services/StudentLeaderboardService.cs (row carries Username only)
- tests/MathLearning.Tests/Endpoints/PupilNamePrivacyIntegrationTests.cs (new; 4 tests)
- tests/MathLearning.Tests/Endpoints/PublicIdentitySurfaceTests.cs (3 expectations moved from DisplayName to nickname/fallback)
- openapi.yaml (`leaderboardOptIn`, `UpdateProfileRequest.leaderboardOptIn`, search description)
- docs/mobile_api_contract.md ("Pupil names and leaderboard opt-in")
- docs/API_ENDPOINT_INVENTORY.md (PUT profile and search rows)

## Validation
Validation run: red focused run: 4 failed, 0 passed. | Focused after change (privacy, public identity, leaderboard endpoints, student leaderboard, DB-backed Redis service, read bounds, school leaderboard, route contract, leaderboard data, friends): 72 passed, 0 failed. | Full MathLearning.Tests on local PostgreSQL 16 with POSTGRES_PROVIDER_TESTS_REQUIRED=1: 1474 passed, 0 skipped, 0 failed, exit 0. | dotnet format whitespace verify on the 9 touched code and test files: 25 findings, all on lines outside this change (OrderByScore/LocalScoreOf in DbBackedRedisLeaderboardService, GetProfileByIdAsync indentation in UserEndpoints); 0 findings on changed lines; new files clean.
Validation not run: CI (not run; push only to a preserve/ ref); main; deploy; migration (none, no schema change); a real Redis instance (the Redis-backed path was not exercised); Flutter client.

## Exceptions and learning
Mistakes observed: none
Budget overrun: medium limits are 6 changed files and 4 searches; this run changed 12 files and used 14 searches. Recorded as is, Completion capped at 75; the topic-order change is a separate run.
Waste: three compile-only retries in the new test file (missing usings, wrong factory type); the local PostgreSQL cluster was down once before the red run and was restarted.
Missed: none.
Follow-up: the unregistered `Infrastructure/Services/RedisLeaderboardService.cs` still falls back to the user id and reads a `user_metadata` hash with no writer. It is not wired, so it was left untouched.
Residual risk: with Redis configured, opted-out pupils are removed at read time, so ranks can skip numbers until the sorted sets are rebuilt. Public profile by id stays readable after an opt-out (nickname only).
Documentation impact: openapi.yaml, docs/mobile_api_contract.md and docs/API_ENDPOINT_INVENTORY.md updated.
Cross-repo impact: other pupils' names change from display name to nickname on deploy; the mobile client must not assume that `displayName` equals the real name. `leaderboardOptIn` is a new optional-by-default field.

## Delivery
State: Needs merge
Branch/PR: preserve/server-privacy-topic-order-<sha> (no PR; not merged; no deploy)
Commit SHA: self
Completion %: 75
