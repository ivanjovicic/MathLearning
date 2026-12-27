# Backend API Endpoint Inventory

Last aligned: 2026-07-30
Repo: `ivanjovicic/MathLearning`

This inventory is for agents and backend/mobile contract work. It is intentionally compact: route, auth, owner file, and notes. Always inspect the owning endpoint file before changing a route.

**Route compatibility audit:** [`BACKEND_ROUTE_COMPATIBILITY_AUDIT.md`](BACKEND_ROUTE_COMPATIBILITY_AUDIT.md)  
**Current coverage audits:** [`BACKEND_TEST_COVERAGE_AUDIT_2026_07_03.md`](BACKEND_TEST_COVERAGE_AUDIT_2026_07_03.md), [`BACKEND_TEST_COVERAGE_AUDIT_2026_07_03_PASS2.md`](BACKEND_TEST_COVERAGE_AUDIT_2026_07_03_PASS2.md)

Primary source: `src/MathLearning.Api/Program.cs` plus endpoint files under `src/MathLearning.Api/Endpoints/`.

## Inventory rules

Update this file whenever routes, payload/response semantics, auth policy, idempotency or canonical/legacy status changes. Do not mark behavior verified only from documentation.

Auth legend:

| Value | Meaning |
|---|---|
| Public | No authentication required. |
| Auth | Authenticated user required. |
| Admin | Exact admin role/policy required. |
| Content author | Admin or content-author policy required. |
| Mixed | Inspect owning endpoint file. |
| Legacy | Compatibility-only surface. |

---

## Runtime / health / observability

| Method | Route | Auth | Owner | Notes |
|---|---|---|---|---|
| GET | `/` | Public | `Program.cs` | Basic API running response. |
| GET | `/health` | Public | `Program.cs` | ASP.NET health checks. |
| GET | `/health/background-jobs` | Public | `Program.cs` | Background-job startup state. |
| GET | `/api/health/background-jobs` | Public | `Program.cs` | API alias. |
| GET | `/metrics` | Admin (`UiTokensAdminPolicy`) | `Program.cs` | Process/rate-limit metrics; anonymous access is denied. |
| GET | `/api/health/` | Public | `HealthEndpoints.cs` | Basic liveness. |
| GET | `/api/health/db` | Public | `HealthEndpoints.cs` | Bounded DB probe with only safe status/reason/timestamp fields. |
| GET | `/api/health/ready` | Public | `HealthEndpoints.cs` | Bounded dependency readiness probe with only safe status/reason/timestamp fields. |
| GET | `/api/health/schema` | Admin (`UiTokensAdminPolicy`) | `HealthEndpoints.cs` | Admin-only migration/schema diagnostics. |
| GET | `/health/schema` | Admin (`UiTokensAdminPolicy`) | `HealthEndpoints.cs` | Admin-only canonical schema-health alias. |
| GET | `/api/idempotency/observability/*` | Admin | `IdempotencyObservabilityEndpoints.cs` | Safe idempotency telemetry. |
| GET | `/api/monitoring/jobs` | Admin (`UiTokensAdminPolicy`) | `Program.cs` | Admin-only mock monitoring payload. |
| GET | `/api/monitoring/logs` | Admin (`UiTokensAdminPolicy`) | `MonitoringLogEndpoints.cs` | Redacted log file read. |
| GET | `/api/monitoring/logs-advanced` | Admin (`UiTokensAdminPolicy`) | `MonitoringLogEndpoints.cs` | Redacted bounded filtered log read. |
| GET | `/api/logs/recent` | Admin (`UiTokensAdminPolicy`) | `LoggingEndpoints.cs` | Redacted DB log read. |

---

## Authentication

Owner: `AuthEndpoints.cs`

Mobile registration rejection logs include a bounded diagnostic reason
(`username_format`, `username_length`, `email_format`, `password_length`, `password_policy`,
`identity_validation`, `account_conflict`, `registration_rate_limited`,
`registration_db_failure`, or `registration_unexpected`), HTTP status and
correlation/trace IDs. Public response bodies stay generic and may include a
safe machine-readable `code` (`invalid_username`, `invalid_email`,
`invalid_password`, `registration_invalid`, `registration_conflict`,
`registration_unavailable`, `registration_unexpected`). Unexpected failures do
not log exception messages or request/account data. The registration password
policy is 10–256 characters through the Identity validator; the endpoint only
applies the pre-hash maximum of 256. Usernames are trimmed and limited to
3–128 characters, and canonical email is limited to 254 characters; login
accepts existing passwords.

Flutter Web against Production requires an explicit `Cors:AllowedOrigins` entry
for the web origin. Development/Test already enable permissive CORS. Do not use
`AllowAnyOrigin` with credentials in Production.

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| POST | `/auth/mobile/register` | Public | Canonical mobile | Uses `IAccountProvisioningService` for Identity + `UserProfile`, then issues tokens only after mandatory state is durable. Generic registration failures, real email parsing, confirmed managed/no-email provisioning. |
| POST | `/auth/login` | Public | Canonical | Lockout-aware login. Typed safe failures: `invalid_credentials`, `account_incomplete`, `login_rate_limited`, `login_unavailable`; 429 responses include `Retry-After`. |
| POST | `/api/auth/login` | Public | Compatibility alias | Same handler and lockout/throttle/incomplete-account contract as `/auth/login`. |
| POST | `/auth/password/forgot` | Public | Canonical | Generic 202 response for matching and non-matching email; rate limited by normalized email and network/device; production Hangfire arguments contain only the stable Identity user id, with the same delivery job run inline in Test/Development. |
| POST | `/auth/password/reset` | Public | Canonical | Identity token reset; safe invalid/policy/rate-limit failures; relational success transactionally commits the Identity password/security-stamp update with revocation of all refresh tokens. |
| POST | `/auth/refresh` | Public | Canonical | Single-use token rotation; invalid/replayed/stamp-mismatch cases use `401 refresh_invalid`, throttling uses `429 refresh_rate_limited` with `Retry-After`. Model length drift remains BACKEND-TEST-012. |
| POST | `/auth/logout` | Public | Canonical | Anonymous idempotent logout; active, revoked, and unknown refresh tokens all return `204 No Content`. |
| POST | `/auth/revoke-all` | Auth | Canonical | Revokes all current-user refresh tokens and invalidates existing access tokens by rotating the user security stamp. |
| POST | `/auth/register` | Public/legacy | Legacy alias | Delegates mandatory Identity + profile creation to the same `IAccountProvisioningService` owner as mobile register; tokens only after complete account. Generic conflict/failure contract. |

---

## Users / profile / settings

Owner: `UserEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| GET | `/api/users/profile` | Auth | Canonical mobile | Current profile and appearance. |
| PUT | `/api/users/profile` | Auth | Canonical mobile | Update current profile. |
| GET | `/api/users/stats` | Auth | Canonical | Current-user statistics. |
| GET | `/api/users/search` | Auth | Canonical | Bounded search; public identity allowlist tested. |
| GET | `/api/user/profile/{userId}` | Auth | Public-profile read | Privacy allowlist tested. |
| GET | `/api/users/{userId}/profile` | Auth | Compatibility alias | Profile-by-id alias. |
| GET | `/api/user/coins` | Auth | Legacy read | Current coin/progress summary. |
| GET | `/api/user/daily-hints` | Auth | Legacy read | Daily hints alias. |
| GET | `/api/user/hints/daily` | Auth | Legacy read | Daily hints alias. |
| GET | `/users/{userId}/settings` | Auth | Canonical settings | Route user must equal auth user. |
| PATCH | `/users/{userId}/settings` | Auth | Canonical settings | Route user must equal auth user. |
| POST | `/users/{id}/avatar` | Auth | Legacy upload | Owner-only, size/type/content validation. |
| GET | `/users/{id}/avatar/{fileName}` | Auth | Legacy read | Owner-only; static avatar bypass blocked. |

---

## Quiz and SRS

Owners: `QuizEndpoints.cs`, `SrsEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| POST | `/api/quiz/start` | Auth | Canonical | Body uses numeric `subtopicId` (or topic id fallback when no subtopic matches). Only published, non-deleted, structurally playable questions are returned. Empty content is `404 NO_PLAYABLE_QUESTIONS`; pre-answer shape omits answer key and full solution material. |
| GET | `/api/quiz/questions` | Auth | Legacy/mobile content | Compatibility-only. Use `subtopicId` or confirmed `topic_<numericId>`; never derive identity from a localized title. Same playable-content gate and `404 NO_PLAYABLE_QUESTIONS`. |
| POST | `/api/quiz/questions` | Auth | Legacy/mobile content | Posted question request; count bounded; explicit `subtopicId` or numeric topic key required; same playable-content gate. |
| POST | `/api/quiz/next-question` | Auth | Canonical/adaptive | Next question is limited to published, non-deleted, structurally playable content; pre-answer shape omits answer key and full solution material. |
| POST | `/api/quiz/answer` | Auth | Canonical P0 mutation | Requires caller-owned active quiz session and issued question membership; missing/malformed `quizId` is `400 QUIZ_SESSION_ID_REQUIRED`, invalid/foreign/expired/completed/non-issued session is stable `404 QUIZ_SESSION_NOT_FOUND`. Ledger used when operation keys are supplied; no-key mode remains the documented compatibility path from BACKEND-TEST-013. Optional reviewed MathVisual is POST-only and read from the signed issued-version manifest; legacy/offline/practice paths omit it. |
| POST | `/api/quiz/offline-submit` | Auth | Canonical offline | Requires a caller-owned server-issued quiz session and a versioned issued-question snapshot for every new answer. Missing, foreign, unissued, unusable-snapshot or missing-live-row cases fail closed with generic `404 QUIZ_SESSION_NOT_FOUND`; grading uses the issued snapshot, never current live answer content. Replays do not re-settle. Durable analytics handoff remains BACKEND-TEST-022. |
| POST | `/api/quiz/batch-submit` | Auth | Legacy alias | Compatibility adapter to offline-submit; legacy operation-key aliases do not bypass caller-owned issued-session and snapshot checks. |
| POST | `/api/quiz/srs/update` | Auth | Canonical P0 mutation | Ledger used when operation keys are supplied. |
| GET | `/api/quiz/srs/daily` | Auth | Canonical SRS read | Due cards with fallback padding; pre-answer question shape omits answer key and full solution material. |
| GET | `/api/quiz/srs/mixed` | Auth | Canonical SRS read | Due plus random mix; pre-answer question shape omits answer key and full solution material. |
| GET | `/api/quiz/srs/streak` | Auth | SRS read | Current streak. |

---

## Practice sessions

Owner: `PracticeSessionEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| POST | `/api/practice/session/start` | Auth | Canonical | Starts user-owned session; no playable published content returns `404 NO_PLAYABLE_QUESTIONS`. Success is an `ApiResult` envelope and question options are `{ id, text, ... }` DTOs. |
| POST | `/api/practice/session/{sessionId:guid}/answer` | Auth | Canonical | Ownership enforced. |
| POST | `/api/practice/session/{sessionId:guid}/complete` | Auth | Canonical | Ownership enforced. |

---

## Adaptive

Owner: `AdaptiveEndpoints.cs`, `AdaptiveApiFacade.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| POST | `/api/adaptive/session/start` | Auth | Canonical P0 mutation | Uses the shared idempotency ledger when `operationId` and `idempotencyKey` are supplied; replay returns the raw `AdaptiveSessionDto` snapshot. Legacy no-key requests remain accepted but explicitly non-retryable. |
| GET | `/api/adaptive/path` | Auth | Canonical mobile | Raw Learning Map `{ nodes, edges, recommendedNext, generatedAt }`; empty user data returns `200` with `nodes: []` and `emptyReason`. |
| GET | `/api/adaptive/recommendations` | Auth | Compatibility alias | Same response as canonical `/api/recommendations/practice`. |

---

## Progress

Owner: `ProgressEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| GET | `/api/progress/overview` | Auth | Canonical mobile | Attempts, accuracy, streak and freezes. |
| GET | `/api/progress/weak-areas` | Auth | Canonical | Lowest-accuracy subtopics. |
| GET | `/api/progress/topics` | Auth | Canonical | Topic progress with `playableQuestionCount` and `canStartQuiz`. Unlock follows the nearest previous topic that has playable content (>=60% accuracy). |
| GET | `/api/progress/topics/{topicId}/subtopics` | Auth | Canonical | Subtopic ids/counts, `unlocked`, and `canStartQuiz` for classic quiz start (`subtopicId`). |
| GET | `/api/topics/progress` | Auth | Legacy alias | Topic-progress alias. |
| GET | `/api/topics/{topicId}/subtopics` | Auth | Legacy alias | Subtopic-progress alias. |
| POST | `/api/progress/sync` | Auth | Mobile sync | Server-verifiable settlement; legacy completed/day payloads are rejected. |

---

## Leaderboard

Owner: `LeaderboardEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| GET | `/api/leaderboard/student` | Auth | Canonical | String-safe rank/pagination contract. Cursor is versioned and bound to normalized `scope` + `period`; invalid or mismatched cursors return `400`. |
| GET | `/api/leaderboard/friends` | Auth | Canonical | Friends leaderboard; `/api/leaderboard/rivals` remains the compatibility alias. |
| GET | `/api/leaderboard/global` | Auth | Legacy canonical read | Legacy global leaderboard read surface. |
| GET | `/api/leaderboard/schools` | Auth | Canonical | School aggregate leaderboard. |
| GET | `/api/leaderboard/schools/{schoolId}` | Auth | Canonical | School leaderboard details / neighbors. |
| GET | `/api/leaderboard/schools/history/{schoolId}` | Auth | Canonical | School leaderboard history. |

---

## Economy / seasons / shop

Owner: `EconomySettlementEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| POST | `/api/economy/coins/spend` | Auth | Canonical P0 | Idempotent economy transaction. |
| POST | `/api/economy/hints/use` | Auth | Canonical P0 | Free hint or coin debit. |
| GET | `/api/economy/rewards/preview` | Auth | Canonical read | Must not mutate. |
| POST | `/api/economy/rewards/claim` | Auth | Canonical P0 | Idempotent reward claim. |
| POST | `/api/shop/streak-freeze/purchase` | Auth | Canonical P0 | Idempotent purchase. |
| POST | `/api/seasons/daily-run-claim` | Auth | Canonical P0 | Season Daily Run XP; chest day must fall in the selected/owning season calendar window. |
| POST | `/api/seasons/milestones/{milestoneId}/claim` | Auth | Canonical P0 | Season milestone claim; `xp` rewards go through `IXpTrackingService` (`season:{seasonId}:milestone:{milestoneId}`). |
| POST | `/api/admin/economy/rewards/grant` | Admin | Admin | Actor from auth, target from body. |

---

## Cosmetics and Daily Run

Owners: `CosmeticsEndpoints.cs`, `AvatarEndpoints.cs`, `DailyRunEndpoints.cs`

| Method | Route | Auth | Status | Notes |
|---|---|---|---|---|
| GET | `/api/cosmetics/catalog` | Auth | Canonical mobile | Published catalog, ETag support; `catalogVersion` now mirrors the applied catalog revision key. |
| GET | `/api/cosmetics/inventory` | Auth | Canonical mobile | Current-user inventory/fragments. |
| GET | `/api/cosmetics/avatar` | Auth | Canonical mobile | Current equipped slots. |
| PUT | `/api/cosmetics/avatar` | Auth | Canonical mobile | Ownership-validated equip. |
| GET | `/api/cosmetics/reward-track` | Auth | Platform/legacy | Unlock/claimability uses `UserSeasonProgress.EarnedXp` for the selected season (not lifetime `UserProfile.Xp`). Explicit `seasonId` must pass the shared active/`reward_lock` claim-window policy; draft/scheduled/completed/archived/future seasons return not found. `trackType=free` is usable without premium state; `trackType=premium` is deny-by-default until a persisted premium entitlement owner exists (no schema in this change). Current Flutter has no runtime caller. |
| POST | `/api/cosmetics/reward-track/claim` | Auth | Platform/legacy | Same season XP, claim-window and premium fail-closed policy as GET. Duplicate same-tier claims are deterministic already-claimed with one inventory/claim mutation. Rejected claims write nothing. Stable transport errors remain `{ error }` BadRequest / NotFound. |
| POST | `/api/cosmetics/items/{itemKey}/claim` | Auth | Canonical P0 | Consume server-issued cosmetic item entitlement via cosmetics ledger. |
| POST | `/api/cosmetics/fragments/grant` | Auth | Canonical P0 | Daily Run server-derived grant or consume server-issued fragment entitlement via cosmetics ledger. |
| POST | `/api/daily-run/chest/claim` | Auth | Canonical P0 | Server-authoritative Policy B idempotency. |

Legacy avatar routes remain compatibility-only. Do not expand them for new mobile behavior.

---

## Hints / coins / powerups legacy surfaces

| Route family | Auth | Status | Notes |
|---|---|---|---|
| `/api/hints/*` | Auth | Canonical read + deprecated aliases | `POST /api/economy/hints/use` is the only paid-hint settlement path; `GET /api/hints/questions/{id}/*` is read-only and legacy `/api/questions/{id}/hint/*` aliases return `410 Gone`. |
| `/api/coins/*` | Auth | Legacy read + removed mutations | `POST /api/coins/earn` and `POST /api/coins/spend` return `410 Gone`; keep `/balance`, `/history`, and `/leaderboard` as compatibility read models only. |
| `/api/powerups/*` | Auth | Legacy read + removed mutation | `POST /api/powerups/streak-freeze/buy` returns `410 Gone`; canonical purchase is `/api/shop/streak-freeze/purchase`. |

---

## Analytics / recommendations / explanations

| Method/family | Auth | Owner | Notes |
|---|---|---|---|
| `/api/analytics/*` | Auth | `AnalyticsEndpoints.cs` | Claim-derived user scope. Page capped at 100; page size preserves prior clamp semantics. HTTP contracts covered by BACKEND-TEST-029. Database-level paging remains BACKEND-TEST-045. |
| GET `/api/recommendations/practice` | Auth | `AnalyticsEndpoints.cs` | Canonical practice recommendation route. JSON fields: `practiceId`, `topicId`, `topicName`, `reason`, `priorityScore`, `recommendedDifficulty`; bounded paging. |
| GET `/api/analytics/mastery` | Auth | `AnalyticsEndpoints.cs` + `IAdaptiveLearningService` | Current-user topic mastery list; empty list is `200`; safe `401`/`403`/`500` behavior. |
| GET `/api/explanations/problem/{problemId}` | Auth | `ExplanationEndpoints.cs` | Blank language defaults to `en`; stable safe not-found response. |
| POST `/api/explanations/generate` | Auth | `ExplanationEndpoints.cs` | Validator short-circuit and safe not-found/500 tests added. Input/cost hardening remains BACKEND-TEST-043. |
| POST `/api/explanations/mistake-analysis` | Auth | `ExplanationEndpoints.cs` | Validator and safe-error tests added. Input/cost hardening remains BACKEND-TEST-043. |

---

## Question authoring / sync

| Method/family | Auth | Owner | Notes |
|---|---|---|---|
| POST `/api/questions/validate` | Content author | `QuestionAuthoringEndpoints.cs` | Dry-run validation. |
| POST `/api/questions/preview` | Content author | `QuestionAuthoringEndpoints.cs` | Safe preview. |
| POST `/api/questions/save-draft` | Content author | `QuestionAuthoringEndpoints.cs` | Persists draft. |
| POST `/api/questions/publish` | Content author | `QuestionAuthoringEndpoints.cs` | Publishes version. |
| GET `/api/questions/{id}/versions` | Content author | `QuestionAuthoringEndpoints.cs` | Version history. |
| GET `/api/questions/{id}/validation` | Content author | `QuestionAuthoringEndpoints.cs` | Latest validation. |
| POST `/api/questions/{id}/revalidate` | Content author | `QuestionAuthoringEndpoints.cs` | Revalidation. |
| GET `/api/admin/sync/dead-letters` | Admin | `AdminSyncController.cs` | Sync dead-letter list now includes the dead-letter ID. |
| POST `/api/admin/sync/dead-letters/{deadLetterId}/redrive` | Admin | `AdminSyncController.cs` | Redrive by dead-letter ID; sync identity is scoped per user/device. |
| GET | `/api/offline/bundle` | Auth | `SyncEndpoints.cs` | Canonical offline bundle. Locale resolves from user settings first, then `Accept-Language`. Only published, non-deleted questions are eligible. `Manifest.Version` is the content revision; `Manifest.SnapshotVersion` is the user snapshot revision. |
| GET | `/api/offline/bundle/manifest` | Auth | `SyncEndpoints.cs` | Manifest-only offline bundle response with the same content/snapshot version semantics and published-question filtering. |
| `/api/sync/*` | Auth | `SyncEndpoints.cs` | Reject payload/auth user mismatch. |
| POST `/api/devices/register` | Auth | `SyncEndpoints.cs` | Create a device once; existing active devices return 409 and revoked devices remain revoked. |
| POST `/api/devices/credential/replace` | Auth | `SyncEndpoints.cs` | Explicit owner-only, version-checked credential replacement for active devices. |

`QuestionEndpoints.MapQuestionEndpoints` has been removed. `/api/questions/*` authoring remains owned by `QuestionAuthoringEndpoints`; learner question delivery stays on quiz/adaptive/offline surfaces.

---

## Maintenance

| Method | Route | Auth | Owner | Notes |
|---|---|---|---|---|
| POST | `/api/maintenance/rebuild-indexes` | Admin (`UiTokensAdminPolicy`) | `MaintenanceEndpoints.cs` | Legacy route retained; runs `ANALYZE` only and automatic `REINDEX` is disabled. Injected shared service, cancellation and in-process non-overlap; distributed lock/audit remains BACKEND-TEST-042. |
| GET | `/api/maintenance/index-health` | Admin (`UiTokensAdminPolicy`) | `MaintenanceEndpoints.cs` | Read-only injected health query; positive admin contract tested. |
| GET | `/api/maintenance/index-stats` | Admin (`UiTokensAdminPolicy`) | `MaintenanceEndpoints.cs` | Read-only; no longer invokes rebuild or `ANALYZE`. Contract verifies zero rebuild calls. |

---

## Bug reports

| Method | Route | Auth | Owner | Notes |
|---|---|---|---|---|
| POST | `/api/bugs/report` | Auth | `BugEndpoints.cs` | Authenticated creation; screenshot DTOs now point at the authorized bug attachment route, not a storage path. Input/storage hardening remains BACKEND-TEST-025. |
| GET | `/api/bugs/mine` | Auth | `BugEndpoints.cs` | Current-user rows only; page capped at 1,000. Invalid page size preserves default 50. |
| GET | `/api/bugs/` | Admin (`UiTokensAdminPolicy`) | `BugEndpoints.cs` | Global list; page capped at 1,000. Invalid page size preserves default 20. |
| GET | `/api/bugs/{id:guid}` | Admin (`UiTokensAdminPolicy`) | `BugEndpoints.cs` | Read any report. |
| GET | `/api/bugs/{id:guid}/screenshot` | Auth | `BugEndpoints.cs` | Reporter/admin-only byte stream for private screenshots; anonymous/static `/uploads/screenshots/*` access remains blocked. |
| PATCH | `/api/bugs/{id:guid}` | Admin (`UiTokensAdminPolicy`) | `BugEndpoints.cs` | Update status/assignee. |

Endpoint and service layers both normalize bug-report paging for defense-in-depth.

---

## Canonical mobile P0 mutation checklist

| Endpoint | Operation type / policy | Evidence area |
|---|---|---|
| `POST /api/quiz/answer` | `quiz_answer` | Quiz answer idempotency and mobile-contract tests. |
| `POST /api/quiz/srs/update` | `srs_update` | SRS idempotency and mobile-contract tests. |
| `POST /api/daily-run/chest/claim` | `daily_run_chest_claim`, Policy B | Daily Run idempotency tests. |
| `POST /api/seasons/daily-run-claim` | `season_daily_run_claim` | Economy contract/idempotency tests. |
| `POST /api/seasons/milestones/{milestoneId}/claim` | `season_milestone_claim` | Economy contract/idempotency tests. |
| `POST /api/cosmetics/fragments/grant` | `cosmetics_fragment_grant` | Cosmetics contract/idempotency tests. |
| `POST /api/cosmetics/items/{itemKey}/claim` | `cosmetics_item_claim` | Cosmetics contract/idempotency tests. |
| `POST /api/cosmetics/purchase` | `cosmetics_shop_purchase` | Cosmetics purchase/idempotency tests. |
| `POST /api/economy/coins/spend` | `economy_coins_spend` | Economy idempotency/contract tests. |
| `POST /api/economy/hints/use` | `economy_hint_use` | Economy idempotency/contract tests. |
| `POST /api/economy/rewards/claim` | `economy_reward_claim` | Economy idempotency/contract tests. |
| `POST /api/shop/streak-freeze/purchase` | `shop_streak_freeze_purchase` | Economy idempotency/contract tests. |
