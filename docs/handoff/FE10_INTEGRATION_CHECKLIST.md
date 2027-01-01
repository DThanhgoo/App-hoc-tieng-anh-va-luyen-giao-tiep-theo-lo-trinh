# FE-10 integration checklist — 21 project functions

Status reflects the current `develop` integration and available handover/test evidence. A frontend implementation or unit test is not acceptance of a real Backend/Firebase flow.

| # | Function | Owner | Status | Evidence / remaining acceptance |
|---:|---|---|---|---|
| 1 | Registration, email/password sign-in, password reset | Thành | PARTIAL | Auth flows and regression tests exist. Verify real Firebase plus `/me/sync`, error paths, and persisted profile on Android. |
| 2 | Google Sign-In | Thành | PARTIAL | Firebase Google flow is integrated and covered by tests. Android account sign-in and Backend sync E2E remain unconfirmed. |
| 3 | User profile | Thành | PARTIAL | Profile client uses `GET/PATCH /me`; BE-04 provides `PATCH /me`. Verify values persist after reload and re-authentication against the real Backend. |
| 4 | Placement assessment | Trí | PARTIAL | PR #6 learning code includes the 20-question flow and tests. Verify real question/attempt APIs and server scoring. |
| 5 | Choose A1–B1 level | Trí | PARTIAL | PR #6 onboarding supports placement or self-selection. Verify `PUT /me/learning-profile` persistence and AuthGate after re-login. |
| 6 | Progress-based lesson unlocking | Trí | PARTIAL | PR #6 roadmap/quiz flow handles locked lessons and reloads progress. Verify server authorization and unlock persistence. |
| 7 | Vocabulary and flashcards | Trí | PARTIAL | PR #6 includes lesson vocabulary/flashcards and shared speech integration. Verify real lesson data and Android audio. |
| 8 | Grammar and sentence patterns | Trí | PARTIAL | PR #6 lesson screen displays grammar/examples. Verify full lesson detail from the real API. |
| 9 | Listening practice | Đức | PARTIAL | CV-07 client and tests exist. Verify BE-06/BE-07 and the Lesson-to-Listening flow with real lesson data. |
| 10 | Lesson quizzes | Trí | PARTIAL | PR #6 includes quiz submission and server-result handling. Verify real quiz/attempt endpoints and persisted results. |
| 11 | Fill-in and sentence ordering | Trí | BLOCKED | LR-09/LR-10 are not implemented; P0 scope and API contract are outstanding. |
| 12 | Vocabulary notebook | Trí | BLOCKED | LR-11 is not implemented; P0 scope and BE-12 are outstanding. |
| 13 | Scripted conversations | Đức | PARTIAL | CV-01/CV-02 client and tests exist. Verify BE-09 scenarios/completion and real user progress. |
| 14 | AI conversation | Đức | BLOCKED | CV-04 awaits BE-10 and a working server-side AI provider; no client mock counts as completion. |
| 15 | Speech recognition | Đức | PARTIAL | CV-05 permission/STT lifecycle has emulator evidence. Test speech input on a physical Android device. |
| 16 | Text-to-speech | Đức | PARTIAL | CV-06 has emulator evidence; verify audible output and fallback on a physical Android device. |
| 17 | AI grammar correction | Đức | NOT STARTED | No implementation or acceptance evidence is available for this P1 function. |
| 18 | Learning progress statistics | Trí | PARTIAL | PR #6 progress screen uses server data and has tests. Verify real `/me/progress` persistence after attempts and relaunch. |
| 19 | Learning streak | Thành | PARTIAL | FE-12 client/model/ViewModel and tests exist. Verify real streak response and study-date behavior with Backend. |
| 20 | Study reminders | Thành | PARTIAL | FE-13 opt-in/token lifecycle and race regression tests exist. Real token persistence, Android 13+ permission E2E, and an actual FCM push remain unverified. |
| 21 | Leaderboard | Thành | PARTIAL | FE-14 client and tests exist. Verify the real endpoint and server-provided rank/points. |

## Integration gates

- PR #6 learning code is present in the current `develop` integration. LR-01 through LR-08 are **PARTIAL** per Cao Trí's handover, not `NOT STARTED`; LR-09 through LR-11 remain blocked as described above.
- BE-04 `PATCH /me` is present, but this review has not verified persistence against a running Backend/MySQL. Profile and learning-profile persistence are not marked done.
- No real FCM push was received during this review. A registered-token API response alone is not FCM delivery acceptance.
- FE-10 is not complete until P0 real-API flows, Android integration, persistence, and required speech/conversation E2E are verified.
