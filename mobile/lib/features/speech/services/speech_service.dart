import '../models/speech_models.dart';

/// Shared abstraction for Android Speech-to-Text (STT) and Text-to-Speech (TTS).
///
/// Owned by Võ Thiên Đức (`features/speech/`). Reused by Conversation, AI Tutor,
/// Listening, and Trí's Flashcard module without duplicating speech plugins.
///
/// Security/privacy note: Implementations MUST NOT log raw voice transcripts.
abstract class SpeechService {
  bool get isSttSupported;
  bool get isTtsSupported;

  Future<SpeechPermissionStatus> checkMicrophonePermission();

  /// Requests microphone permission on demand (never at app startup).
  Future<SpeechPermissionStatus> requestMicrophonePermission();

  Future<bool> openAppSettings();

  Future<void> startListening({
    String localeId = 'en_US',
    required void Function(SpeechRecognitionResult result) onResult,
    required void Function(SpeechError error) onError,
    void Function()? onDone,
  });

  Future<void> stopListening();

  Future<void> cancelListening();

  Future<void> speak(
    String text, {
    String localeId = 'en-US',
    double speechRate = 0.5,
    void Function()? onStart,
    void Function()? onComplete,
    void Function(SpeechError error)? onError,
  });

  Future<void> stopSpeaking();

  Future<void> dispose();
}
