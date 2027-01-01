# Speech Module (`features/speech/`) – Tích hợp Android & Handoff

Chủ sở hữu: **Võ Thiên Đức** (CV-05, CV-06, CV-08).
Đã được Nguyễn Doãn Thành duyệt tích hợp có giới hạn vào `pubspec.yaml`, `AndroidManifest.xml`, và `app.dart`.

## 1. Contract dùng chung (cho Trí – Flashcard và các màn hình của Đức)
Import một điểm duy nhất:
```dart
import 'package:roadmap/features/speech/speech.dart';
```

Cách sử dụng trong Flashcard (Trí) hoặc bất kỳ màn hình nào (không tự cài thêm plugin TTS):
```dart
final speechService = resolveSpeechService(context);
final speechController = SpeechController(service: speechService);
// Khi người dùng bấm nút nghe từ vựng:
await speechController.speak(vocab.word, localeId: 'en-US');
// Nhớ gọi speechController.dispose() khi rời màn hình.
```

## 2. Cấu hình đã tích hợp (theo duyệt của Thành)
- `mobile/pubspec.yaml`:
  - `speech_to_text: ^7.0.0` (locked `7.5.0`)
  - `flutter_tts: ^4.2.2` (locked `4.2.5`)
  - `permission_handler: ^11.3.1` (locked `11.4.0`)
- `mobile/android/app/src/main/AndroidManifest.xml`:
  - `android.permission.RECORD_AUDIO`
  - `<queries>` cho `android.speech.RecognitionService` và `android.intent.action.TTS_SERVICE`
- `mobile/lib/app.dart`:
  - Đăng ký `Provider<SpeechService>` dùng `AndroidSpeechService()` (lazy init, tự `dispose()` khi đóng app).
- `MockSpeechService` chỉ dành cho dev/test tường minh; không bao giờ fallback sang mock khi engine thật lỗi.
