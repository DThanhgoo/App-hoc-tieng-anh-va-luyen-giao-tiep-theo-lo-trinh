# FE-10 — UI redesign QA handoff

## Scope and evidence

- Branch: `feature/doan-thanh-ui-polish`, HEAD `f5eaa04` (`merge: integrate latest backend and vocabulary audio from develop`).
- This pass is limited to the requested Flutter presentation fixes and verification/handoff. No backend, database, API contract, dependency, or learning-rule changes were made.
- The 18 local Stitch PNG references are linked below. UI-19–21 have no separate Stitch image and use the shared design system.
- No APK was installed or launched, and no after screenshots were captured. Per the latest environment instruction, BlueStacks is for Nguyễn Doãn Thành's manual check; no Computer Use automation or other emulator was used. Therefore no screen is marked `VERIFIED` and no pixel-match claim is made.
- The Stitch project is a dynamic web project; its live screens were not independently captured during this validation. Local PNGs remain the image references.

## Screen mapping and status

`PARTIAL` means implementation or code-level checks exist, but the requested rendered Android comparison and manual validation are incomplete. The “After image” column is intentionally explicit rather than using a mock or fabricated screenshot.

| ID | Stitch reference | Flutter mapping | Status | After image / notes |
|---|---|---|---|---|
| UI-01 | [home.png](../design/screens/account/home.png) | [home_screen.dart](../../mobile/lib/features/home/views/home_screen.dart) | PARTIAL | Not captured; removed the extra activity section and retained real progress, current lesson, and quick practice actions. |
| UI-02 | [roadmap.png](../design/screens/learning/roadmap.png) | [roadmap_screen.dart](../../mobile/lib/features/roadmap/views/roadmap_screen.dart) | PARTIAL | Not captured; server lesson states remain authoritative and locked lessons do not navigate. |
| UI-03 | [conversation-hub.png](../design/screens/conversation/conversation-hub.png) | [conversation_screen.dart](../../mobile/lib/features/conversation/views/conversation_screen.dart) | PARTIAL | Not captured; shared navigation and conversation suggestion labeling updated. |
| UI-04 | [profile.png](../design/screens/account/profile.png) | [profile_screen.dart](../../mobile/lib/features/profile/views/profile_screen.dart) | PARTIAL | Not captured; displays completed/total lessons and completion percent from the existing progress response; unsupported word-count/streak figures are not invented. |
| UI-05 | [login.png](../design/screens/account/login.png) | [login_screen.dart](../../mobile/lib/features/auth/views/login_screen.dart) | PARTIAL | Not captured; existing Firebase email/password, Google sign-in, validation, and reset navigation were not visually verified. |
| UI-06 | [register.png](../design/screens/account/register.png) | [register_screen.dart](../../mobile/lib/features/auth/views/register_screen.dart) | PARTIAL | Not captured; existing name/email/password/confirmation validation was not visually verified. |
| UI-07 | [forgot-password.png](../design/screens/account/forgot-password.png) | [forgot_password_screen.dart](../../mobile/lib/features/auth/views/forgot_password_screen.dart) | PARTIAL | Not captured; existing Firebase reset flow and success/error states were not visually verified. |
| UI-08 | [onboarding.png](../design/screens/learning/onboarding.png) | [onboarding_screen.dart](../../mobile/lib/features/onboarding/views/onboarding_screen.dart) | PARTIAL | Not captured; goal/placement/level layout updated without changing onboarding behavior. |
| UI-09 | [placement-test.png](../design/screens/learning/placement-test.png) | [placement_screen.dart](../../mobile/lib/features/onboarding/views/placement_screen.dart), [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; placement uses the shared question page; answer scoring behavior was not changed. |
| UI-10 | [placement-result.png](../design/screens/learning/placement-result.png) | [placement_screen.dart](../../mobile/lib/features/onboarding/views/placement_screen.dart), [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; result/level confirmation flow was not visually verified on Android. |
| UI-11 | [lesson.png](../design/screens/learning/lesson.png) | [lesson_screen.dart](../../mobile/lib/features/lesson/views/lesson_screen.dart) | PARTIAL | Not captured; vocabulary divider is now light/thin. Current vocabulary DTO only provides `id`, `word`, `meaningVi`, and `example`; IPA, POS, and translated examples are not available to the screen. |
| UI-12 | [flashcard.png](../design/screens/learning/flashcard.png) | [flashcards.dart](../../mobile/lib/features/vocabulary/views/flashcards.dart) | PARTIAL | Not captured; compact audio pill, blue Vietnamese meaning, 12dp footer corners, right-side next arrow, compact-width label, and full-screen front/back/footer are implemented. Local MP3/TTS regression tests pass; Android audio output and Stitch visual match remain unverified. Missing IPA/POS/example translation remain data/contract limitations. |
| UI-13 | [listening.png](../design/screens/conversation/listening.png) | [listening_screen.dart](../../mobile/lib/features/listening/views/listening_screen.dart) | PARTIAL | Not captured; existing listening repository, SpeechService, and question flow were not visually verified on Android. |
| UI-14 | [quiz.png](../design/screens/learning/quiz.png) | [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; progress/options/footer layout updated; answers are not exposed before submission. |
| UI-15 | [quiz-result.png](../design/screens/learning/quiz-result.png) | [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; result continues to use server-returned score and unlock state. |
| UI-16 | [scripted-conversation.png](../design/screens/conversation/scripted-conversation.png) | [scenario_screen.dart](../../mobile/lib/features/conversation/views/scenario_screen.dart) | PARTIAL | Not captured; existing scenario, speech, and completion behavior were not visually verified. |
| UI-17 | [ai-conversation.png](../design/screens/conversation/ai-conversation.png) | [ai_tutor_screen.dart](../../mobile/lib/features/ai_tutor/views/ai_tutor_screen.dart) | PARTIAL | Not captured; existing AI API, STT/TTS, loading, and retry flow were not visually verified; no AI response was mocked. |
| UI-18 | [progress.png](../design/screens/learning/progress.png) | [progress_screen.dart](../../mobile/lib/features/progress/views/progress_screen.dart) | PARTIAL | Not captured; current-level and unit progress use existing server data. |
| UI-19 | No individual Stitch image | [streak_screen.dart](../../mobile/lib/features/streak/views/streak_screen.dart) | PARTIAL | Not captured; shared palette applied. Flutter calls `/me/streak`, but this branch has no matching Backend controller, so real API data is blocked. |
| UI-20 | No individual Stitch image | [leaderboard_screen.dart](../../mobile/lib/features/leaderboard/views/leaderboard_screen.dart) | PARTIAL | Not captured; duplicate Top 3 entries removed and API ranks sorted. Flutter calls `/leaderboard`, but this branch has no matching Backend controller; live data is blocked. |
| UI-21 | No individual Stitch image | [notification_screen.dart](../../mobile/lib/features/notification/views/notification_screen.dart) | PARTIAL | Not captured; permission/FCM lifecycle retained; error icon uses the Material color-scheme error token. Flutter calls `/me/device-tokens`, but this branch has no matching Backend controller; delivery/persistence E2E is blocked. |

## Files changed

The list below records earlier redesign files. Additional files changed in this acceptance pass:

- [lesson_screen.dart](../../mobile/lib/features/lesson/views/lesson_screen.dart)
- [flashcards.dart](../../mobile/lib/features/vocabulary/views/flashcards.dart)
- [flashcards_audio_test.dart](../../mobile/test/features/vocabulary/flashcards_audio_test.dart)
- [learning_test.dart](../../mobile/test/learning/learning_test.dart)
- [UI_REDESIGN_QA.md](UI_REDESIGN_QA.md)
- [FE10_INTEGRATION_CHECKLIST.md](FE10_INTEGRATION_CHECKLIST.md)

- [conversation_screen.dart](../../mobile/lib/features/conversation/views/conversation_screen.dart)
- [home_screen.dart](../../mobile/lib/features/home/views/home_screen.dart)
- [leaderboard_screen.dart](../../mobile/lib/features/leaderboard/views/leaderboard_screen.dart)
- [lesson_screen.dart](../../mobile/lib/features/lesson/views/lesson_screen.dart)
- [onboarding_screen.dart](../../mobile/lib/features/onboarding/views/onboarding_screen.dart)
- [profile_screen.dart](../../mobile/lib/features/profile/views/profile_screen.dart)
- [progress_screen.dart](../../mobile/lib/features/progress/views/progress_screen.dart)
- [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart)
- [roadmap_screen.dart](../../mobile/lib/features/roadmap/views/roadmap_screen.dart)
- [streak_screen.dart](../../mobile/lib/features/streak/views/streak_screen.dart)
- [notification_screen.dart](../../mobile/lib/features/notification/views/notification_screen.dart)
- [flashcards.dart](../../mobile/lib/features/vocabulary/views/flashcards.dart)
- [learning_test.dart](../../mobile/test/learning/learning_test.dart)
- [profile_screen_test.dart](../../mobile/test/widget/profile_screen_test.dart)

## Validation results

| Command | Result |
|---|---|
| `dart format` on the 4 modified Dart files | PASS; 4 files checked, 0 changed. |
| `flutter analyze` | PASS; no issues found. |
| `flutter test` | PASS; 117 tests. |
| `flutter build apk --debug` | PASS; built `mobile/build/app/outputs/flutter-apk/app-debug.apk`. |
| `git diff --check` | PASS. |
| `backend\mvnw.cmd test` | PASS; 34 tests, 0 failures/errors; 9 MySQL integration tests skipped because their integration gate was not enabled. |
| Android install/launch, visual comparison, audio, and navigation smoke test | BLOCKED / NOT RUN; the APK was built but not installed/launched. No after screenshots exist. |
| Live Backend/Firebase/FCM/Gemini E2E | NOT RUN; unit/controller tests are not evidence of live service acceptance. |

## Vocabulary source audit (read-only; not imported)

The following are fresh structural counts from `D:\EnglishRoadmap-Data` and the repository's 60-row reviewed demo file. They do not certify semantic correctness, CEFR placement, licensing, or database import.

| Check | Result |
|---|---|
| `vocab_5000_final.csv` rows | 4,978; this is not 5,000 validated terms. |
| `vocab_quiz_final.csv` rows | 2,532; not validated against live lesson/question IDs or imported. |
| A1 / A2 / B1 / B2 rows | 400 / 797 / 1,394 / 2,387. B2 remains outside the A1–B1 roadmap. |
| Raw lesson labels A1 / A2 / B1 | 20 / 40 / 70; these are source labels, not lessons confirmed in the app database. |
| Duplicate IDs / duplicate `(word, POS, example)` groups | 0 / 0. |
| Missing `meaning_vi` by A1 / A2 / B1 / B2 | 232 / 428 / 741 / 1,170 (2,571 total). |
| Missing original IPA | 8 total: 0 / 0 / 1 / 7 by A1 / A2 / B1 / B2. |
| Missing `example_en` / `example_vi` | 0 / 0 structurally; text quality has not been reviewed in full. |
| Audio manifest/ZIP | 4,978 of 4,978 CSV IDs match an `OK_ZIP` manifest entry and a non-empty ZIP member; this does not verify audible quality on Android. |
| Reviewed demo file | 60 rows (20 per A1/A2/B1); IDs and words map to the source, but it is a separate curated file, not merged into the production CSV or database. |

These counts differ from the current [DATA_QA.md](cao_tri_vocabulary/DATA_QA.md), which reports all 4,978 rows missing `meaning_vi` and `example_vi`. That discrepancy needs reconciliation by the vocabulary owner before any import or quality claim. The 60-row review file also contains curated meanings/examples that are not copied into the raw source. No source data was changed or loaded into MySQL.

## Remaining work and blockers

1. Nguyễn Doãn Thành: install `mobile\build\app\outputs\flutter-apk\app-debug.apk` in the already-running BlueStacks, then capture the app screens at dimensions comparable to the supplied Stitch references. Do not use another emulator. Keep all UI statuses `PARTIAL` until after-images and visual checks are attached.
2. On BlueStacks, check narrow viewport/text scaling, scroll, keyboard, back navigation, loading/empty/error/retry, lesson → flashcard → roadmap, flashcard flip/advance/complete, local MP3 playback/stop, and TTS fallback.
3. Use authorized test accounts/services for Firebase auth, scenario completion, AI conversation, FCM permission/token/push, and real API flows. The current test/build results do not establish these E2E outcomes.
4. Placement retries are not idempotent from the current Flutter client: Backend accepts optional `Idempotency-Key`, but `LearningRepository.submit` sends none. The API contract says a client should generate and reuse one UUID with the same answer set. Trí owns this mobile feature; obtain owner approval before changing it.
5. Backend source has no controllers for `/me/streak`, `/leaderboard`, or `/me/device-tokens`, although Flutter clients call them. These require the Backend owner (BE-12–BE-15 scope); do not add duplicate backend work here.
6. Vocabulary response DTO does not provide IPA, POS, or Vietnamese example translations. Keep these absent rather than fabricate content; request approved contract/data work from Phát and feature owner Trí if required.
7. Reconcile the raw CSV counts with the existing data-QA report and review the remaining vocabulary/audio licensing and content quality. No migration, seed, or import was run; live database counts remain unknown.
8. UI-19–21 have no dedicated Stitch references; assess them against the shared design system, not as exact Stitch matches.
9. No files have been staged or committed. Do not merge until Nguyễn Doãn Thành accepts manual visual evidence and owners approve any out-of-scope API/data work.

## Manual BlueStacks checklist for handoff

- [ ] Confirm the installed APK is the newly built debug artifact above.
- [ ] Compare UI-01–18 individually to the linked Stitch reference; capture front/back flashcard states separately.
- [ ] Check UI-19–21 against the shared design tokens; do not label them exact Stitch matches.
- [ ] Exercise narrow layout, text scaling, long content, keyboard, scroll, and back navigation.
- [ ] Test auth, roadmap locks, server quiz result/unlock, scenario, AI, listening, and audio with live services where available.
- [ ] Record device/display size, API/service availability, screenshot filenames, and any remaining differences; then update each status based on evidence.
