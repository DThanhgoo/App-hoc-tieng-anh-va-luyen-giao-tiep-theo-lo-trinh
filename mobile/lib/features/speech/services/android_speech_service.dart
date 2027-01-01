import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/speech_models.dart';
import 'speech_service.dart';

/// Thin abstraction over permission requests so [AndroidSpeechService]
/// stays unit-testable without platform channels.
abstract class MicrophonePermissionGateway {
  Future<SpeechPermissionStatus> checkStatus();
  Future<SpeechPermissionStatus> request();
  Future<bool> openSettings();
}

class PermissionHandlerMicrophoneGateway
    implements MicrophonePermissionGateway {
  const PermissionHandlerMicrophoneGateway();

  @override
  Future<SpeechPermissionStatus> checkStatus() async {
    try {
      final status = await ph.Permission.microphone.status;
      return _mapStatus(status);
    } on MissingPluginException {
      return SpeechPermissionStatus.unknown;
    } on PlatformException {
      return SpeechPermissionStatus.unknown;
    }
  }

  @override
  Future<SpeechPermissionStatus> request() async {
    try {
      final status = await ph.Permission.microphone.request();
      return _mapStatus(status);
    } on MissingPluginException {
      return SpeechPermissionStatus.unknown;
    } on PlatformException {
      return SpeechPermissionStatus.unknown;
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      return await ph.openAppSettings();
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  SpeechPermissionStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return SpeechPermissionStatus.granted;
    }
    if (status.isPermanentlyDenied) {
      return SpeechPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) {
      return SpeechPermissionStatus.restricted;
    }
    return SpeechPermissionStatus.denied;
  }
}

/// Thin abstraction over STT engine for clean lifecycle and testability.
abstract class SttEngineAdapter {
  bool get isListening;

  Future<bool> initialize({
    required void Function(String errorMessage, bool permanent) onError,
    required void Function(String status) onStatus,
  });

  Future<void> listen({
    required String localeId,
    required void Function(String words, bool finalResult) onResult,
  });

  Future<void> stop();
  Future<void> cancel();
}

class SpeechToTextEngineAdapter implements SttEngineAdapter {
  SpeechToText? _speechToText;

  SpeechToText _ensureInstance() => _speechToText ??= SpeechToText();

  @override
  bool get isListening => _speechToText?.isListening ?? false;

  @override
  Future<bool> initialize({
    required void Function(String errorMessage, bool permanent) onError,
    required void Function(String status) onStatus,
  }) {
    return _ensureInstance().initialize(
      onError: (SpeechRecognitionError error) {
        onError(error.errorMsg, error.permanent);
      },
      onStatus: onStatus,
      debugLogging: false,
    );
  }

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String words, bool finalResult) onResult,
  }) {
    return _ensureInstance().listen(
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
    );
  }

  @override
  Future<void> stop() async {
    final instance = _speechToText;
    if (instance != null && instance.isListening) {
      await instance.stop();
    }
  }

  @override
  Future<void> cancel() async {
    final instance = _speechToText;
    if (instance != null && instance.isListening) {
      await instance.cancel();
    }
  }
}

/// Thin abstraction over TTS engine for clean lifecycle and testability.
abstract class TtsEngineAdapter {
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required void Function(dynamic message) onError,
  });

  Future<bool> isLanguageAvailable(String localeId);
  Future<void> setLanguage(String localeId);
  Future<void> setSpeechRate(double rate);
  Future<void> setVolume(double volume);
  Future<void> setPitch(double pitch);
  Future<bool> speak(String text);
  Future<void> stop();
}

class FlutterTtsEngineAdapter implements TtsEngineAdapter {
  FlutterTts? _flutterTts;

  FlutterTts _ensureInstance() => _flutterTts ??= FlutterTts();

  @override
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required void Function(dynamic message) onError,
  }) {
    final tts = _ensureInstance();
    tts.setStartHandler(onStart);
    tts.setCompletionHandler(onComplete);
    tts.setCancelHandler(onCancel);
    tts.setErrorHandler(onError);
  }

  @override
  Future<bool> isLanguageAvailable(String localeId) async {
    final result = await _ensureInstance().isLanguageAvailable(localeId);
    return result == true || result == 1;
  }

  @override
  Future<void> setLanguage(String localeId) async {
    await _ensureInstance().setLanguage(localeId);
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _ensureInstance().setSpeechRate(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _ensureInstance().setVolume(volume);
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _ensureInstance().setPitch(pitch);
  }

  @override
  Future<bool> speak(String text) async {
    final result = await _ensureInstance().speak(text);
    return result == 1 || result == true;
  }

  @override
  Future<void> stop() async {
    final tts = _flutterTts;
    if (tts != null) {
      await tts.stop();
    }
  }
}

/// Real Android implementation of [SpeechService] backed by `speech_to_text`,
/// `flutter_tts`, and `permission_handler`.
///
/// Design guarantees:
/// - Lazy engine initialization (never triggers permissions or platform
///   channels during app startup or widget tests).
/// - Strict mutual exclusion: starting STT always stops TTS first; starting
///   TTS always cancels STT first.
/// - Lifecycle-aware: pauses/stops active speech when app leaves foreground.
/// - Privacy-safe: never logs raw voice transcripts or spoken user text.
class AndroidSpeechService
    with WidgetsBindingObserver
    implements SpeechService {
  final SttEngineAdapter _stt;
  final TtsEngineAdapter _tts;
  final MicrophonePermissionGateway _permissions;
  final bool _observeLifecycle;

  bool _sttInitialized = false;
  bool _sttAvailable;
  bool _ttsInitialized = false;
  bool _ttsAvailable;
  bool _isDisposed = false;
  bool _observerAttached = false;
  bool _isSpeaking = false;

  void Function(SpeechError error)? _activeSttError;
  void Function()? _activeSttDone;

  VoidCallback? _activeTtsStart;
  VoidCallback? _activeTtsComplete;
  void Function(SpeechError error)? _activeTtsError;

  AndroidSpeechService({
    SttEngineAdapter? sttAdapter,
    TtsEngineAdapter? ttsAdapter,
    MicrophonePermissionGateway? permissionGateway,
    bool? sttSupportedOverride,
    bool? ttsSupportedOverride,
    this._observeLifecycle = true,
  }) : _stt = sttAdapter ?? SpeechToTextEngineAdapter(),
       _tts = ttsAdapter ?? FlutterTtsEngineAdapter(),
       _permissions =
           permissionGateway ?? const PermissionHandlerMicrophoneGateway(),
       _sttAvailable =
           sttSupportedOverride ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android),
       _ttsAvailable =
           ttsSupportedOverride ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  @override
  bool get isSttSupported => _sttAvailable;

  @override
  bool get isTtsSupported => _ttsAvailable;

  void _attachLifecycleObserverIfNeeded() {
    if (!_observeLifecycle || _observerAttached || _isDisposed) return;
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    } catch (_) {
      // Safe no-op when no WidgetsBinding is active (e.g., pure unit tests).
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      cancelListening();
      stopSpeaking();
    }
  }

  @override
  Future<SpeechPermissionStatus> checkMicrophonePermission() {
    return _permissions.checkStatus();
  }

  @override
  Future<SpeechPermissionStatus> requestMicrophonePermission() {
    return _permissions.request();
  }

  @override
  Future<bool> openAppSettings() {
    return _permissions.openSettings();
  }

  @override
  Future<void> startListening({
    String localeId = 'en_US',
    required void Function(SpeechRecognitionResult result) onResult,
    required void Function(SpeechError error) onError,
    void Function()? onDone,
  }) async {
    if (_isDisposed) return;

    if (!_sttAvailable) {
      onError(SpeechError.notSupported());
      return;
    }

    _attachLifecycleObserverIfNeeded();

    // Enforce mutual exclusion at service level: never record during TTS.
    if (_isSpeaking) {
      await stopSpeaking();
    }

    _activeSttError = onError;
    _activeSttDone = onDone;

    try {
      if (!_sttInitialized) {
        final initialized = await _stt.initialize(
          onError: _handleSttError,
          onStatus: _handleSttStatus,
        );
        _sttInitialized = initialized;
        if (!initialized) {
          _sttAvailable = false;
          _emitSttError(SpeechError.notSupported());
          return;
        }
      }

      if (_isDisposed) return;

      await _stt.listen(
        localeId: localeId,
        onResult: (words, finalResult) {
          if (_isDisposed) return;
          onResult(
            SpeechRecognitionResult(transcript: words, isFinal: finalResult),
          );
          if (finalResult) {
            _emitSttDone();
          }
        },
      );
    } on MissingPluginException {
      _sttAvailable = false;
      _emitSttError(SpeechError.notSupported());
    } on PlatformException catch (e) {
      _emitSttError(mapSttErrorMessage(e.code));
    } catch (_) {
      _emitSttError(SpeechError.unknown());
    }
  }

  void _handleSttError(String errorMessage, bool permanent) {
    if (_isDisposed) return;
    _emitSttError(mapSttErrorMessage(errorMessage));
  }

  void _handleSttStatus(String status) {
    if (_isDisposed) return;
    final normalized = status.toLowerCase();
    if (normalized == 'done' || normalized == 'notlistening') {
      _emitSttDone();
    }
  }

  void _emitSttError(SpeechError error) {
    final callback = _activeSttError;
    _activeSttError = null;
    _activeSttDone = null;
    callback?.call(error);
  }

  void _emitSttDone() {
    final callback = _activeSttDone;
    _activeSttDone = null;
    _activeSttError = null;
    callback?.call();
  }

  @override
  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {
      // Ignore engine stop errors during cleanup.
    }
    _emitSttDone();
  }

  @override
  Future<void> cancelListening() async {
    _activeSttError = null;
    _activeSttDone = null;
    try {
      await _stt.cancel();
    } catch (_) {
      // Ignore engine cancel errors during cleanup.
    }
  }

  Future<bool> _configureTtsLanguage(String requestedLocale) async {
    final candidates = <String>[
      requestedLocale,
      if (requestedLocale != 'en-US') 'en-US',
      'en-GB',
      'en',
    ];

    for (final locale in candidates) {
      try {
        final available = await _tts.isLanguageAvailable(locale);
        if (available) {
          await _tts.setLanguage(locale);
          return true;
        }
      } catch (_) {
        // Try next fallback English locale.
      }
    }
    return false;
  }

  void _ensureTtsHandlersConfigured() {
    if (_ttsInitialized) return;
    _tts.setHandlers(
      onStart: () {
        if (_isDisposed) return;
        _isSpeaking = true;
        _activeTtsStart?.call();
      },
      onComplete: () {
        if (_isDisposed) return;
        _isSpeaking = false;
        final complete = _activeTtsComplete;
        _clearTtsCallbacks();
        complete?.call();
      },
      onCancel: () {
        if (_isDisposed) return;
        _isSpeaking = false;
        _clearTtsCallbacks();
      },
      onError: (_) {
        if (_isDisposed) return;
        _isSpeaking = false;
        final errorCallback = _activeTtsError;
        _clearTtsCallbacks();
        errorCallback?.call(SpeechError.ttsFailed());
      },
    );
    _ttsInitialized = true;
  }

  void _clearTtsCallbacks() {
    _activeTtsStart = null;
    _activeTtsComplete = null;
    _activeTtsError = null;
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
    if (_isDisposed) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    if (!_ttsAvailable) {
      onError?.call(SpeechError.ttsUnavailable());
      return;
    }

    _attachLifecycleObserverIfNeeded();

    // Enforce mutual exclusion at service level: never speak while recording.
    await cancelListening();

    if (_isSpeaking) {
      await stopSpeaking();
    }

    _activeTtsStart = onStart;
    _activeTtsComplete = onComplete;
    _activeTtsError = onError;

    try {
      _ensureTtsHandlersConfigured();

      final languageReady = await _configureTtsLanguage(localeId);
      if (!languageReady) {
        _ttsAvailable = false;
        final err = _activeTtsError;
        _clearTtsCallbacks();
        err?.call(SpeechError.ttsUnavailable());
        return;
      }

      await _tts.setSpeechRate(speechRate.clamp(0.1, 1.0));
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      final started = await _tts.speak(trimmed);
      if (!started) {
        _isSpeaking = false;
        final err = _activeTtsError;
        _clearTtsCallbacks();
        err?.call(SpeechError.ttsFailed());
      } else {
        _isSpeaking = true;
        _activeTtsStart?.call();
      }
    } on MissingPluginException {
      _ttsAvailable = false;
      _isSpeaking = false;
      final err = _activeTtsError;
      _clearTtsCallbacks();
      err?.call(SpeechError.ttsUnavailable());
    } on PlatformException {
      _isSpeaking = false;
      final err = _activeTtsError;
      _clearTtsCallbacks();
      err?.call(SpeechError.ttsFailed());
    } catch (_) {
      _isSpeaking = false;
      final err = _activeTtsError;
      _clearTtsCallbacks();
      err?.call(SpeechError.ttsFailed());
    }
  }

  @override
  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    _clearTtsCallbacks();
    if (!_ttsInitialized) return;
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore engine stop errors during cleanup.
    }
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    if (_observerAttached) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {
        // Ignore if binding is already torn down.
      }
      _observerAttached = false;
    }
    await cancelListening();
    await stopSpeaking();
  }

  /// Maps Android `speech_to_text` error identifiers to safe Vietnamese errors.
  @visibleForTesting
  static SpeechError mapSttErrorMessage(String rawError) {
    final normalized = rawError.trim().toLowerCase();
    if (normalized.contains('network') || normalized.contains('offline')) {
      return SpeechError.offline();
    }
    if (normalized.contains('permission')) {
      return SpeechError.permissionDenied();
    }
    if (normalized.contains('no_match') ||
        normalized.contains('speech_timeout') ||
        normalized.contains('empty')) {
      return SpeechError.emptyTranscription();
    }
    if (normalized.contains('busy')) {
      return SpeechError.busy();
    }
    if (normalized.contains('not_supported') ||
        normalized.contains('unavailable') ||
        normalized.contains('recognizer')) {
      return SpeechError.notSupported();
    }
    return SpeechError.unknown();
  }
}
