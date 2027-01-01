# Tài liệu Bàn giao Giai đoạn 1 — Võ Thiên Đức (`CV-01` → `CV-08`)

- **Thành viên:** Võ Thiên Đức
- **Branch:** `feature/thien-duc-conversation`
- **Pull Request:** `#3` (`feature/thien-duc-conversation` → `develop`, không tự merge)
- **URL PR:** https://github.com/DThanhgoo/App-hoc-tieng-anh-va-luyen-giao-tiep-theo-lo-trinh/pull/3
- **Phạm vi:** `CV-01` đến `CV-08` (không bao gồm P1 `CV-09`)
- **Mục tiêu:** Demo Giai đoạn 1 trước `03/01/2027`

---

## 1. Kiến trúc triển khai

Toàn bộ 4 module tuân thủ kiến trúc chung trong `docs/ARCHITECTURE.md` và `AGENTS.md`:

```text
Flutter Screen (View)
  -> ViewModel (ChangeNotifier) + SpeechController (ChangeNotifier + WidgetsBindingObserver)
    -> Repository Interface (Remote*Repository | Mock*Repository) / SpeechService (AndroidSpeechService | MockSpeechService | UnavailableSpeechService)
      -> Shared ApiClient (Dio + AuthInterceptor Bearer Firebase ID token) / Android Speech & TTS Plugins
```

Nguyên tắc bắt buộc đã tuân thủ:
- **Không tạo `MaterialApp` riêng** trong feature; dùng chung `AppTheme`, `AppScaffold`, `LoadingView`, `ErrorView`, `EmptyView`, `PrimaryButton` của Thành.
- **Views không gọi Dio/Firebase trực tiếp**; toàn bộ dữ liệu đi qua Repository + ViewModel.
- **Tuyệt đối không gọi AI provider trực tiếp từ Flutter**, không lưu API key ở client, không dựng phản hồi AI giả khi lỗi.
- **Mock chỉ bật tường minh** qua `--dart-define=USE_MOCK_CONVERSATION=true` hoặc trong unit/widget test (kèm `MockModeBanner` rõ ràng); chế độ mặc định (`USE_MOCK_CONVERSATION=false`) luôn gọi Backend thật và hiển thị `ErrorView` khi API lỗi/chưa sẵn sàng.
- **Quyền riêng tư:** Không ghi log voice transcript, câu thoại riêng tư, hay Firebase ID token.
- **Loại trừ đồng thời STT/TTS:** Được chặn ở cả 2 lớp (`SpeechController` và `AndroidSpeechService`); tự động dừng STT/TTS và đồng bộ lại UI khi app xuống nền (`inactive`/`paused`/`detached`) hoặc rời màn hình (`dispose`).

---

## 2. Danh sách file triển khai

### 2.1. Shared files (đã được Nguyễn Doãn Thành duyệt sửa có giới hạn)
- `mobile/pubspec.yaml` & `mobile/pubspec.lock`
- `mobile/android/app/src/main/AndroidManifest.xml`
- `mobile/lib/app.dart`

### 2.2. Module `speech` (`CV-05`, `CV-06`, `CV-08`)
- `mobile/lib/features/speech/speech.dart` — barrel export dùng chung + `resolveSpeechService(context)`
- `mobile/lib/features/speech/models/speech_models.dart` — `SpeechPermissionStatus`, `SpeechStatus`, `SpeechErrorType`, `SpeechError`, `SpeechRecognitionResult`
- `mobile/lib/features/speech/services/speech_service.dart` — interface `SpeechService`
- `mobile/lib/features/speech/services/android_speech_service.dart` — implementation Android thật (`speech_to_text`, `flutter_tts`, `permission_handler`, `WidgetsBindingObserver`, locale fallback `en-US` → `en-GB` → `en`)
- `mobile/lib/features/speech/services/unavailable_speech_service.dart` — fallback an toàn khi thiếu plugin
- `mobile/lib/features/speech/services/mock_speech_service.dart` — mock tường minh cho dev/test
- `mobile/lib/features/speech/viewmodels/speech_controller.dart` — `ChangeNotifier` + `WidgetsBindingObserver` quản lý STT/TTS, permission on-demand, mutual exclusion, lifecycle reset
- `mobile/lib/features/speech/widgets/speech_error_banner.dart` — banner lỗi tiếng Việt kèm nút `Thử lại` / `Mở cài đặt`
- `mobile/lib/features/speech/README.md` — tóm tắt contract dùng chung

### 2.3. Module `conversation` (`CV-01`, `CV-02`)
- `mobile/lib/features/conversation/models/scenario_models.dart`
- `mobile/lib/features/conversation/repositories/conversation_repository.dart`
- `mobile/lib/features/conversation/repositories/remote_conversation_repository.dart`
- `mobile/lib/features/conversation/repositories/mock_conversation_repository.dart`
- `mobile/lib/features/conversation/viewmodels/conversation_hub_viewmodel.dart`
- `mobile/lib/features/conversation/viewmodels/scenario_viewmodel.dart`
- `mobile/lib/features/conversation/widgets/conversation_bubble.dart` — `ConversationBubble` & `MockModeBanner` dùng chung với `ai_tutor`
- `mobile/lib/features/conversation/views/conversation_screen.dart`
- `mobile/lib/features/conversation/views/scenario_screen.dart`

### 2.4. Module `listening` (`CV-07`)
- `mobile/lib/features/listening/models/listening_models.dart`
- `mobile/lib/features/listening/repositories/listening_repository.dart`
- `mobile/lib/features/listening/repositories/remote_listening_repository.dart`
- `mobile/lib/features/listening/repositories/mock_listening_repository.dart`
- `mobile/lib/features/listening/viewmodels/listening_viewmodel.dart`
- `mobile/lib/features/listening/views/listening_screen.dart`

### 2.5. Module `ai_tutor` (`CV-03`, `CV-04`)
- `mobile/lib/features/ai_tutor/models/ai_tutor_models.dart`
- `mobile/lib/features/ai_tutor/utils/client_message_id_generator.dart` — UUID v4 thuần Dart (`Random.secure()`)
- `mobile/lib/features/ai_tutor/repositories/ai_tutor_repository.dart`
- `mobile/lib/features/ai_tutor/repositories/remote_ai_tutor_repository.dart`
- `mobile/lib/features/ai_tutor/repositories/mock_ai_tutor_repository.dart`
- `mobile/lib/features/ai_tutor/viewmodels/ai_tutor_viewmodel.dart`
- `mobile/lib/features/ai_tutor/views/ai_tutor_screen.dart`

### 2.6. Bộ kiểm thử tự động (`mobile/test/features/`)
- `mobile/test/features/speech/speech_controller_test.dart`
- `mobile/test/features/speech/android_speech_service_test.dart`
- `mobile/test/features/conversation/conversation_module_test.dart`
- `mobile/test/features/listening/listening_module_test.dart`
- `mobile/test/features/ai_tutor/ai_tutor_module_test.dart`

---

## 3. Dependencies & Cấu hình Android đã tích hợp

| Thành phần | Chi tiết |
|---|---|
| `speech_to_text` | `^7.0.0` (locked `7.5.0`) — dùng `SpeechListenOptions` (không dùng tham số deprecated) |
| `flutter_tts` | `^4.2.2` (locked `4.2.5`) — phát tiếng Anh `en-US`, fallback `en-GB` / `en` |
| `permission_handler` | `^11.3.1` (locked `11.4.0`) — xin quyền `Permission.microphone` đúng lúc dùng + `openAppSettings()` |
| `AndroidManifest.xml` | `<uses-permission android:name="android.permission.RECORD_AUDIO"/>` và `<queries>` cho `android.speech.RecognitionService`, `android.intent.action.TTS_SERVICE` |
| `app.dart` | Đăng ký `Provider<SpeechService>(create: (_) => AndroidSpeechService(), dispose: (_, s) => s.dispose())` |

---

## 4. Routes & Arguments (khớp `docs/ARCHITECTURE.md` & `app_routes.dart`)

| Route | Screen | Arguments | Ghi chú |
|---|---|---|---|
| `/conversation` | `ConversationScreen` | — | Hub chọn kịch bản theo level (lấy từ `AuthViewModel.currentUser?.level`) hoặc mở AI Tutor |
| `/scenario` | `ScenarioScreen` | `ScenarioRouteArgs(scenarioId: int)` | Hội thoại kịch bản >=3 bước, gợi ý on-demand, hoàn thành ở bước cuối |
| `/ai-tutor` | `AiTutorScreen` | `AiTutorRouteArgs(scenarioId: int?)` (tùy chọn) | Hội thoại AI tự do hoặc gắn theo `scenarioId` |
| `/listening` | `ListeningScreen` | `LessonRouteArgs(lessonId: int)` | Luyện nghe TTS `spokenText` theo bài học |

---

## 5. Hướng dẫn tích hợp cho các thành viên

### 5.1. Cho Nguyễn Cao Trí — Tích hợp TTS vào Flashcard (`LR-05`)
Không cần cài thêm plugin TTS. Chỉ import contract chung của Đức:

```dart
import 'package:roadmap/features/speech/speech.dart';

// Trong State của Flashcard:
late final SpeechController _speechController;

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  _speechController = SpeechController(
    service: resolveSpeechService(context),
  );
}

// Khi nhấn nút phát âm từ vựng:
await _speechController.speak(vocabulary.word, localeId: 'en-US');

// Khi rời màn hình:
@override
void dispose() {
  _speechController.dispose();
  super.dispose();
}
```
- Nếu thiết bị không có voice tiếng Anh, `_speechController.hasError` có sẵn thông báo tiếng Việt thân thiện (`SpeechErrorBanner`) và không làm crash Flashcard.

### 5.2. Cho Nguyễn Cao Trí — Mở màn hình Luyện nghe từ `LessonScreen` (`LR-05` → `CV-07`)
Chỉ hiển thị nút khi `lesson.hasListening == true`:

```dart
if (lesson.hasListening)
  OutlinedButton.icon(
    onPressed: () {
      Navigator.pushNamed(
        context,
        AppRoutes.listening,
        arguments: LessonRouteArgs(lessonId: lesson.id),
      );
    },
    icon: const Icon(Icons.headphones_outlined),
    label: const Text('Luyện nghe'),
  );
```

### 5.3. Cho Tấn Phát — Danh sách API Backend đang chờ (`docs/API_CONTRACT.md`)
Mọi endpoint dưới prefix `/api/v1` đều yêu cầu header `Authorization: Bearer <Firebase ID token>`, server tự derive UID từ token:

| Task BE | Method & Path | Request | Response mong đợi | Chặn task FE |
|---|---|---|---|---|
| **BE-09** | `GET /scenarios` (hỗ trợ `?level=A1\|A2\|B1`) | — | `200 {"items":[{"id":1,"title":"...","level":"A2","description":"..."}]}` | CV-01 |
| **BE-09** | `GET /scenarios/{scenarioId}` | — | `200 {"id":1,"title":"...","level":"A2","description":"...","steps":[{"id":11,"orderIndex":1,"partnerText":"...","hints":["..."],"expectedResponses":["..."]}]}` | CV-02 |
| **BE-09** | `POST /scenarios/{scenarioId}/complete` | `{}` | `200 {"completed":true}` (idempotent) | CV-02 |
| **BE-06** | `GET /lessons/{lessonId}/listening` | — | `200 {"items":[{"id":101,"type":"SINGLE_CHOICE","prompt":"...","spokenText":"...","options":[{"id":1001,"text":"..."}]}]}` (không lộ đáp án đúng) | CV-07 |
| **BE-07** | `POST /lessons/{lessonId}/listening-attempts` | `{"answers":[{"questionId":101,"optionId":1001}]}` | `201 {"attemptId":1,"correctCount":2,"totalQuestions":3,"scorePercent":67}` | CV-07 |
| **BE-10** | `POST /conversations` | `{}` hoặc `{"scenarioId":2}` | `201 {"id":42,"level":"A2","scenarioId":2,"createdAt":"2027-01-01T10:00:00Z"}` | CV-04 |
| **BE-10** | `GET /conversations/{sessionId}/messages` | — | `200 {"items":[{"id":1,"role":"ASSISTANT","text":"...","createdAt":"..."}]}` | CV-04 |
| **BE-10** | `POST /conversations/{sessionId}/messages` | `{"clientMessageId":"<uuid-v4>","text":"..."}` | `201 {"userMessage":{...},"assistantMessage":{...}}` (unique theo `sessionId + clientMessageId`, lỗi upstream trả `409/429/502/503`) | CV-04 |

Sau khi Phát merge các endpoint trên vào `develop`, chỉ cần chạy app ở chế độ mặc định (`USE_MOCK_CONVERSATION=false`) trỏ `AppConfig` tới Backend thật để kiểm thử tích hợp end-to-end mà **không phải sửa code Repository**.

### 5.4. Cho Nguyễn Doãn Thành — Review & Tích hợp PR `#3`
- Kiểm tra diff của 4 shared files đã duyệt (`pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml`, `app.dart`).
- Sau khi merge PR `#3` và merge nhánh Auth/Firebase thật + Backend vào `develop`, chạy smoke test end-to-end trên điện thoại Android thật.

---

## 6. Cách chạy kiểm thử & quay video demo

### 6.1. Kiểm thử tự động
```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

### 6.2. Chạy chế độ kết nối Backend thật (mặc định)
- Cài `mobile/build/app/outputs/flutter-apk/app-debug.apk` lên Android hoặc chạy `flutter run`.
- Nếu chưa có Backend: `ConversationScreen` và `AiTutorScreen` sẽ báo lỗi kết nối mạng tiếng Việt + nút `Thử lại` / `Chuyển sang luyện theo kịch bản` (đúng quy chuẩn không mock ngầm).

### 6.3. Chạy chế độ Dev Mock để demo UI + Speech thật (khi Backend chưa sẵn)
```powershell
cd mobile
flutter run --dart-define=USE_MOCK_CONVERSATION=true
```
(Banner `Chế độ dữ liệu mẫu (Dev Mock) — chưa kết nối Backend thật` sẽ hiển thị rõ ràng, trong khi STT/TTS/Quyền micro vẫn chạy qua `AndroidSpeechService` thật.)

### 6.4. Kịch bản quay video demo nhanh (~60–90 giây trên điện thoại Android thật)
1. Mở app → đăng nhập → chọn trình độ `A2` → vào tab **Giao tiếp** (quay rõ badge `A2 Sơ trung cấp` và danh sách kịch bản đúng level).
2. Mở kịch bản **At the Coffee Shop**:
   - Bấm **Nghe** để thu âm loa đọc câu tiếng Anh mẫu (`Nghe` → `Dừng` → `Nghe`).
   - Bấm **Xem gợi ý** để hiện gợi ý & câu mẫu.
   - Bấm nút **Micro** → chọn **Cho phép (While using the app)** → nói 1 câu tiếng Anh thật (ví dụ: *"Could I have an iced latte please"*) → sửa nhẹ chữ trong ô nhập để chứng minh **editable transcript**.
   - Bấm thử **Mic** rồi bấm **Nghe** để chứng minh STT tự dừng khi TTS chạy.
   - Đi hết lượt `1/4` → `4/4` → bấm **Hoàn thành** (chỉ bật ở bước cuối).
3. Bấm **Luyện tiếp với AI Tutor**: mở bàn phím (không bị che/overflow), gõ hoặc nói câu tiếng Anh, gửi và bấm **Nghe phản hồi**.
4. Thoát app bằng nút **HOME** khi đang thu âm rồi mở lại để chứng minh app không crash và tự reset về trạng thái nghỉ.

---

## 7. Tổng hợp trạng thái CV-01 → CV-08 & Blocker còn lại

| ID | Trạng thái | Ghi chú trung thực |
|---|---|---|
| **CV-01** | **PARTIAL** | Xong UI/MVVM/Repo/Test + xác minh Android Emulator; chờ Backend **BE-09**. |
| **CV-02** | **PARTIAL** | Xong 4 bước/gợi ý/TTS/hoàn thành trên Android Emulator; chờ Backend **BE-09**. |
| **CV-03** | **PARTIAL** | Xong UI sạch (đã bỏ demo chips & badge online giả), bàn phím không overflow trên Android; chờ ghép end-to-end với CV-04. |
| **CV-04** | **BLOCKED** | Xong client contract (`clientMessageId` UUID v4, retry, lỗi 409/429/502/503/timeout); chờ Backend **BE-10** + AI provider. |
| **CV-05** | **PARTIAL** | Đã xác minh xin quyền, bật/tắt STT và lifecycle background trên Android Emulator API 37; cần nói thử câu tiếng Anh thật qua micro điện thoại vật lý. |
| **CV-06** | **DONE (Emulator) / PARTIAL (Loa vật lý)** | Đã xác minh TTS thật (`GoogleTtsService`), play/stop, fallback và mutual exclusion STT/TTS trên Android Emulator. |
| **CV-07** | **PARTIAL** | Xong UI/MVVM/Repo/Test không lộ `spokenText` trước khi nộp, bỏ `0:08`; chờ **BE-06/BE-07** và nút mở từ `LessonScreen` (Trí). |
| **CV-08** | **DONE** | Đã xác minh thực tế 3 trạng thái quyền (Allow / Deny / Permanently Denied) + background lifecycle trên Android API 37, không crash. |

### Blocker ngoài phạm vi độc lập của Võ Thiên Đức
1. **Backend (`origin/develop` ở `b2947d8`):** Chưa triển khai **BE-06, BE-07, BE-09, BE-10** và AI provider server-side.
2. **Module của Trí (`LessonScreen`):** Chưa có nút chuyển hướng sang `/listening` với `LessonRouteArgs(lessonId)` trên `develop`.
3. **Thiết bị Android vật lý & video demo:** Máy phát triển không có điện thoại Android thật cắm cáp nên chưa kiểm thử nói tiếng Anh trực tiếp qua micro vật lý và chưa quay video trực tiếp trên máy thật (đã cung cấp sẵn APK, 12 ảnh chụp Android Emulator và kịch bản quay video 60–90 giây ở mục 6.4).
