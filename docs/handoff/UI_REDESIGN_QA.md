# FE-10 — UI redesign QA handoff

## Scope and evidence

- Branch: `feature/doan-thanh-ui-polish`, based on audio/TTS commit `1c81c7c`.
- Scope: Android Flutter UI only. No API contract, schema, backend, or learning-rule changes.
- The 18 local Stitch PNG references are linked below. UI-19–21 have no separate Stitch image and use the shared design system.
- No post-change Android screenshots were captured. The Pixel 4 emulator was available, but the app was not launched on it; therefore no screen is marked `VERIFIED`, no pixel-match claim is made, and Android visual/small-screen validation remains blocked.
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
| UI-11 | [lesson.png](../design/screens/learning/lesson.png) | [lesson_screen.dart](../../mobile/lib/features/lesson/views/lesson_screen.dart) | PARTIAL | Not captured; vocabulary, grammar, and practice sections updated. IPA, POS, and translated examples are not supplied by the current DTO and remain omitted. |
| UI-12 | [flashcard.png](../design/screens/learning/flashcard.png) | [flashcards.dart](../../mobile/lib/features/vocabulary/views/flashcards.dart) | PARTIAL | Not captured; full-screen two-sided flashcard UI implemented; local audio/TTS fallback regression tests pass. Missing IPA/POS/example translation remain data limitations. |
| UI-13 | [listening.png](../design/screens/conversation/listening.png) | [listening_screen.dart](../../mobile/lib/features/listening/views/listening_screen.dart) | PARTIAL | Not captured; existing listening repository, SpeechService, and question flow were not visually verified on Android. |
| UI-14 | [quiz.png](../design/screens/learning/quiz.png) | [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; progress/options/footer layout updated; answers are not exposed before submission. |
| UI-15 | [quiz-result.png](../design/screens/learning/quiz-result.png) | [quiz_screen.dart](../../mobile/lib/features/quiz/views/quiz_screen.dart) | PARTIAL | Not captured; result continues to use server-returned score and unlock state. |
| UI-16 | [scripted-conversation.png](../design/screens/conversation/scripted-conversation.png) | [scenario_screen.dart](../../mobile/lib/features/conversation/views/scenario_screen.dart) | PARTIAL | Not captured; existing scenario, speech, and completion behavior were not visually verified. |
| UI-17 | [ai-conversation.png](../design/screens/conversation/ai-conversation.png) | [ai_tutor_screen.dart](../../mobile/lib/features/ai_tutor/views/ai_tutor_screen.dart) | PARTIAL | Not captured; existing AI API, STT/TTS, loading, and retry flow were not visually verified; no AI response was mocked. |
| UI-18 | [progress.png](../design/screens/learning/progress.png) | [progress_screen.dart](../../mobile/lib/features/progress/views/progress_screen.dart) | PARTIAL | Not captured; current-level and unit progress use existing server data. |
| UI-19 | No individual Stitch image | [streak_screen.dart](../../mobile/lib/features/streak/views/streak_screen.dart) | PARTIAL | Not captured; shared palette applied; streak values remain sourced from the existing service. |
| UI-20 | No individual Stitch image | [leaderboard_screen.dart](../../mobile/lib/features/leaderboard/views/leaderboard_screen.dart) | PARTIAL | Not captured; duplicate Top 3 entries removed and API ranks sorted; user-specific highlighting depends on available API data. |
| UI-21 | No individual Stitch image | [notification_screen.dart](../../mobile/lib/features/notification/views/notification_screen.dart) | PARTIAL | Not captured; permission/FCM lifecycle retained; error icon now uses the Material color-scheme error token. |

## Files changed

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
| `dart format` on changed Dart files | PASS; 14 files checked, no formatting changes in the final pass. |
| Targeted learning, audio, and profile widget tests | PASS; 18 tests. |
| `flutter analyze` | PASS; no issues found. |
| `flutter test` | PASS; 116 tests. |
| `flutter build apk --debug` | PASS; built `mobile/build/app/outputs/flutter-apk/app-debug.apk`. |
| `git diff --check` | PASS. |
| Android visual/manual smoke test and screenshot comparison | BLOCKED / NOT RUN; app was not launched on the available emulator. |
| Real-backend end-to-end verification | NOT RUN. |

## Remaining work and blockers

1. Launch the debug APK on Android/BlueStacks, capture each applicable screen at a size matching its Stitch reference, and compare layout, spacing, typography, and states. Replace `PARTIAL` with `VERIFIED` only after this evidence exists.
2. Verify small-screen, text scaling, keyboard, back navigation, loading/empty/error/retry, and lesson-to-flashcard-to-roadmap flows on-device.
3. Run auth, speech/TTS, scenario, AI, and FCM manual checks with appropriate test accounts/services; no real API E2E is claimed here.
4. The current vocabulary DTO does not provide IPA, part of speech, or Vietnamese example translations. Do not fabricate these fields; request an approved contract change if they become required.
5. UI-19–21 have no dedicated Stitch references; assess them against the shared design system, not as exact Stitch matches.
6. No files have been staged or committed; do not merge until Nguyễn Doãn Thành accepts the visual evidence and owner-specific changes.
