# FE-10 integration checklist — 21 project functions

Status reflects the current `develop` integration and available handover/test evidence. A frontend implementation or unit test is not acceptance of a real Backend/Firebase flow.

| # | Function | Owner | Status | Evidence / remaining acceptance |
|---:|---|---|---|---|
| 1 | Registration, email/password sign-in, password reset | Thành | PARTIAL | Auth flows and regression tests exist. Verify real Firebase plus `/me/sync`, error paths, and persisted profile on Android. |
| 2 | Google Sign-In | Thành | PARTIAL | Firebase Google flow is integrated and covered by tests. Android account sign-in and Backend sync E2E remain unconfirmed. |
| 3 | User profile | Thành | PARTIAL | Profile client uses `GET/PATCH /me`; BE-04 provides `PATCH /me`. Verify values persist after reload and re-authentication against the real Backend. |
| 4 | Placement assessment | Trí | PARTIAL | Placement controller/service, 20-question bank, and server-side scoring are present. Flutter submits to the matching routes, but does not send the optional `Idempotency-Key`; retries can create another attempt. The client change belongs to Trí and needs owner approval. No live API E2E was run. |
| 5 | Choose A1–B1 level | Trí | PARTIAL | PR #6 onboarding supports placement or self-selection. Verify `PUT /me/learning-profile` persistence and AuthGate after re-login. |
| 6 | Progress-based lesson unlocking | Trí | PARTIAL | Roadmap/quiz flow handles locked lessons and reloads progress. Backend calculates quiz score and passes at 70%; persistence and authorization against a running MySQL/API remain unverified. |
| 7 | Vocabulary and flashcards | Trí | PARTIAL | Lesson vocabulary/full-screen flashcard and shared speech integration are present. Backend `Vocabulary` response only has `id`, `word`, `meaningVi`, `example`; no IPA/POS/example translation fields or imported corpus are available. Verify real lesson data and Android audio. |
| 8 | Grammar and sentence patterns | Trí | PARTIAL | PR #6 lesson screen displays grammar/examples. Verify full lesson detail from the real API. |
| 9 | Listening practice | Đức | PARTIAL | Client routes match `GET /lessons/{id}/listening` and `POST /lessons/{id}/listening-attempts`; tests exist. Verify with real lesson data and Android audio. |
| 10 | Lesson quizzes | Trí | PARTIAL | PR #6 includes quiz submission and server-result handling. Verify real quiz/attempt endpoints and persisted results. |
| 11 | Fill-in and sentence ordering | Trí | BLOCKED | LR-09/LR-10 are not implemented; P0 scope and API contract are outstanding. |
| 12 | Vocabulary notebook | Trí | BLOCKED | LR-11 is not implemented; P0 scope and BE-12 are outstanding. |
| 13 | Scripted conversations | Đức | PARTIAL | Scenario list/detail/completion routes and client are present. Verify BE-09 behavior and real user progress against a running service. |
| 14 | AI conversation | Đức | PARTIAL | Conversation controller/service, Gemini provider adapter, and client routes are present. Retry uses the same `clientMessageId`, and Backend returns the previous exchange for a matching retry. Live Gemini/API and Android E2E remain unverified; no mock result is accepted as completion. |
| 15 | Speech recognition | Đức | PARTIAL | CV-05 permission/STT lifecycle code and tests exist. No physical-device speech input was checked in this pass. |
| 16 | Text-to-speech | Đức | PARTIAL | CV-06 code and fallback regression tests exist; audible output and fallback remain unverified on Android in this pass. |
| 17 | AI grammar correction | Đức | NOT STARTED | No implementation or acceptance evidence is available for this P1 function. |
| 18 | Learning progress statistics | Trí | PARTIAL | PR #6 progress screen uses server data and has tests. Verify real `/me/progress` persistence after attempts and relaunch. |
| 19 | Learning streak | Thành | BLOCKED | Flutter calls `GET /me/streak`, but no matching Backend controller exists in this branch. API persistence/date behavior requires Backend owner delivery (BE-12–BE-15 scope). |
| 20 | Study reminders | Thành | BLOCKED | Flutter calls `PUT/DELETE /me/device-tokens`, but no matching Backend controller exists in this branch. FCM opt-in/token UI exists; persistence and delivery require Backend owner delivery and Android E2E. |
| 21 | Leaderboard | Thành | BLOCKED | Flutter calls `GET /leaderboard`, but no matching Backend controller exists in this branch. Server rank/points and real endpoint require Backend owner delivery (BE-12–BE-15 scope). |

## API and integration audit (source-level)

- The current branch contains `UserProfileController`, `PlacementController`, `LearningController`, `ExerciseController`, and `ConversationController`, covering profile, placement, learning-profile, roadmap/progress/lesson, quiz/listening, scenarios, and AI conversation routes. Flutter route paths inspected for these features match those controller mappings.
- Backend computes quiz points and applies the 70% pass/unlock rule. Placement answer evaluation is server-side. This confirms source implementation only; no running Backend/MySQL was used in this validation.
- Placement endpoint accepts optional `Idempotency-Key`, but `LearningRepository.submit` does not send or retain one. The API contract documents retrying the same UUID with the same answers; this remains a concrete mobile integration gap owned by Trí.
- AI message retries preserve `clientMessageId`; the Backend validates it and returns the stored exchange for the same ID/text. A different text with the same ID returns conflict. This is source-level evidence, not live provider acceptance.
- The current Backend DTO `Vocabulary(id, word, meaningVi, example)` cannot provide IPA, POS, or Vietnamese example translations. Do not extend the contract or invent content without Phát/Trí approval.
- Flutter has clients for `/me/streak`, `/leaderboard`, and `/me/device-tokens`, but no corresponding controller routes were found. Leave these endpoints to Backend owner BE-12–BE-15; do not implement duplicates here.
- Conversation, listening, and AI repository readers currently turn a missing/non-list `items` value into an empty list. Feature owners should review whether malformed responses must surface as errors instead of appearing as an empty state.
- `mvnw.cmd test`: 34 tests, 0 failures/errors; 9 MySQL integration tests skipped because their integration gate was not enabled. No real Firebase/Gemini/FCM/API test or database import was performed.
- Flutter validation on this branch: `flutter analyze` clean, `flutter test` 117 passed, and `flutter build apk --debug` succeeded. Android app install/launch and screenshot comparison are not evidenced; use the manual BlueStacks checklist in [UI_REDESIGN_QA.md](UI_REDESIGN_QA.md).

## Integration gates

- PR #6 learning code is present in the current integration. LR-01 through LR-08 remain **PARTIAL** pending real API/Android checks; LR-09 through LR-11 remain blocked as described above.
- BE-04 `PATCH /me` is present, but persistence against a running Backend/MySQL has not been verified. Profile and learning-profile persistence are not marked done.
- No real FCM push was received during this review. A token API implementation or permission UI alone is not FCM delivery acceptance.
- FE-10 is not complete until P0 real-API flows, Android integration, persistence, and required speech/conversation E2E are verified. No task files were staged or committed.
