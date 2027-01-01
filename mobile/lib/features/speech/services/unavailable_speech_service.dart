import '../models/speech_models.dart';
import 'speech_service.dart';

/// Safe default implementation when Android native STT/TTS plugins
/// (`speech_to_text`, `flutter_tts`, `permission_handler`) have not yet been
/// integrated into `pubspec.yaml`, `AndroidManifest.xml`, and `app.dart`.
///
/// Always degrades gracefully without crashing or faking speech capabilities.
class UnavailableSpeechService implements SpeechService {
  const UnavailableSpeechService();

  @override
  bool get isSttSupported => false;

  @override
  bool get isTtsSupported => false;

  @override
  Future<SpeechPermissionStatus> checkMicrophonePermission() async {
    return SpeechPermissionStatus.unknown;
  }

  @override
  Future<SpeechPermissionStatus> requestMicrophonePermission() async {
    return SpeechPermissionStatus.unknown;
  }

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<void> startListening({
    String localeId = 'en_US',
    required void Function(SpeechRecognitionResult result) onResult,
    required void Function(SpeechError error) onError,
    void Function()? onDone,
  }) async {
    onError(SpeechError.notSupported());
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}

  @override
  Future<void> speak(
    String text, {
    String localeId = 'en-US',
    double speechRate = 0.5,
    void Function()? onStart,
    void Function()? onComplete,
    void Function(SpeechError error)? onError,
  }) async {
    onError?.call(SpeechError.ttsUnavailable());
  }

  @override
  Future<void> stopSpeaking() async {}

  @override
  Future<void> dispose() async {}
}
