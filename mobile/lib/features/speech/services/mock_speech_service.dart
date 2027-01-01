import '../models/speech_models.dart';
import 'speech_service.dart';

/// Explicit dev/test mock implementation of [SpeechService].
///
/// Must NEVER be used silently in production mode when real speech plugins fail.
class MockSpeechService implements SpeechService {
  bool sttSupported;
  bool ttsSupported;
  SpeechPermissionStatus currentPermission;
  SpeechPermissionStatus requestedPermissionResult;
  String simulatedTranscript;
  String? partialTranscript;
  SpeechError? simulatedSttError;
  SpeechError? simulatedTtsError;
  bool autoCompleteStt;
  bool autoCompleteTts;
  bool openSettingsResult;

  bool isCurrentlyListening = false;
  bool isCurrentlySpeaking = false;
  int startListeningCallCount = 0;
  int stopListeningCallCount = 0;
  int cancelListeningCallCount = 0;
  int speakCallCount = 0;
  int stopSpeakingCallCount = 0;
  int requestPermissionCallCount = 0;
  int openSettingsCallCount = 0;
  int disposeCallCount = 0;

  String? lastSpokenText;
  String? lastSpokenLocale;
  String? lastListeningLocale;

  void Function()? _activeOnSttDone;
  void Function()? _activeOnTtsComplete;

  MockSpeechService({
    this.sttSupported = true,
    this.ttsSupported = true,
    this.currentPermission = SpeechPermissionStatus.unknown,
    this.requestedPermissionResult = SpeechPermissionStatus.granted,
    this.simulatedTranscript = 'Hello, I would like an iced latte, please.',
    this.partialTranscript,
    this.simulatedSttError,
    this.simulatedTtsError,
    this.autoCompleteStt = false,
    this.autoCompleteTts = true,
    this.openSettingsResult = true,
  });

  @override
  bool get isSttSupported => sttSupported;

  @override
  bool get isTtsSupported => ttsSupported;

  @override
  Future<SpeechPermissionStatus> checkMicrophonePermission() async {
    return currentPermission;
  }

  @override
  Future<SpeechPermissionStatus> requestMicrophonePermission() async {
    requestPermissionCallCount++;
    currentPermission = requestedPermissionResult;
    return currentPermission;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCallCount++;
    return openSettingsResult;
  }

  @override
  Future<void> startListening({
    String localeId = 'en_US',
    required void Function(SpeechRecognitionResult result) onResult,
    required void Function(SpeechError error) onError,
    void Function()? onDone,
  }) async {
    startListeningCallCount++;
    lastListeningLocale = localeId;

    if (!sttSupported) {
      onError(SpeechError.notSupported());
      return;
    }

    if (simulatedSttError != null) {
      isCurrentlyListening = false;
      onError(simulatedSttError!);
      return;
    }

    isCurrentlyListening = true;
    _activeOnSttDone = onDone;

    if (partialTranscript != null) {
      onResult(
        SpeechRecognitionResult(transcript: partialTranscript!, isFinal: false),
      );
    }

    if (autoCompleteStt) {
      if (simulatedTranscript.isNotEmpty) {
        onResult(
          SpeechRecognitionResult(
            transcript: simulatedTranscript,
            isFinal: true,
          ),
        );
      }
      isCurrentlyListening = false;
      onDone?.call();
    }
  }

  void completeListeningManually({String? overrideTranscript}) {
    final text = overrideTranscript ?? simulatedTranscript;
    isCurrentlyListening = false;
    final done = _activeOnSttDone;
    _activeOnSttDone = null;
    if (text.isEmpty) {
      done?.call();
      return;
    }
    done?.call();
  }

  @override
  Future<void> stopListening() async {
    stopListeningCallCount++;
    final wasListening = isCurrentlyListening;
    isCurrentlyListening = false;
    final done = _activeOnSttDone;
    _activeOnSttDone = null;
    if (wasListening) {
      done?.call();
    }
  }

  @override
  Future<void> cancelListening() async {
    cancelListeningCallCount++;
    isCurrentlyListening = false;
    _activeOnSttDone = null;
  }

  @override
  Future<void> speak(
    String text, {
    String localeId = 'en-US',
    double speechRate = 0.5,
    void Function()? onStart,
    void Function()? onComplete,
    void Function(SpeechError error)? onError,
  }) async {
    speakCallCount++;
    lastSpokenText = text;
    lastSpokenLocale = localeId;

    if (!ttsSupported) {
      onError?.call(SpeechError.ttsUnavailable());
      return;
    }

    if (simulatedTtsError != null) {
      isCurrentlySpeaking = false;
      onError?.call(simulatedTtsError!);
      return;
    }

    isCurrentlySpeaking = true;
    _activeOnTtsComplete = onComplete;
    onStart?.call();

    if (autoCompleteTts) {
      isCurrentlySpeaking = false;
      _activeOnTtsComplete = null;
      onComplete?.call();
    }
  }

  void completeSpeakingManually() {
    isCurrentlySpeaking = false;
    final complete = _activeOnTtsComplete;
    _activeOnTtsComplete = null;
    complete?.call();
  }

  @override
  Future<void> stopSpeaking() async {
    stopSpeakingCallCount++;
    isCurrentlySpeaking = false;
    _activeOnTtsComplete = null;
  }

  @override
  Future<void> dispose() async {
    disposeCallCount++;
    isCurrentlyListening = false;
    isCurrentlySpeaking = false;
    _activeOnSttDone = null;
    _activeOnTtsComplete = null;
  }
}
