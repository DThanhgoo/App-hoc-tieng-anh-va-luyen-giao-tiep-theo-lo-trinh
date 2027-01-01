import 'package:flutter/widgets.dart';

import '../models/speech_models.dart';
import '../services/speech_service.dart';

/// Shared state holder for Speech-to-Text and Text-to-Speech.
///
/// Guarantees:
/// - Mutual exclusion: STT never runs simultaneously with TTS.
/// - On-demand microphone permission request with safe denied/unsupported handling.
/// - Editable transcript callback so users can review/edit before sending.
/// - Lifecycle cleanup on [dispose]; never logs private voice transcripts.
class SpeechController extends ChangeNotifier with WidgetsBindingObserver {
  final SpeechService _service;
  final bool ownsService;

  SpeechStatus _status = SpeechStatus.idle;
  SpeechPermissionStatus _permissionStatus = SpeechPermissionStatus.unknown;
  String _transcript = '';
  String? _speakingText;
  SpeechError? _error;
  bool _isDisposed = false;
  bool _observerAttached = false;
  bool _receivedSpeechThisSession = false;
  bool _hadErrorThisSession = false;

  SpeechController({required this._service, this.ownsService = false}) {
    _attachLifecycleObserverIfPossible();
  }

  void _attachLifecycleObserverIfPossible() {
    if (_observerAttached || _isDisposed) return;
    try {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    } catch (_) {
      // Safe no-op in pure unit tests without WidgetsBinding.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      stopAll();
    }
  }

  SpeechStatus get status => _status;
  SpeechPermissionStatus get permissionStatus => _permissionStatus;
  String get transcript => _transcript;
  String? get speakingText => _speakingText;
  SpeechError? get error => _error;
  bool get hasError => _error != null;

  bool get isListening => _status == SpeechStatus.listening;
  bool get isSpeaking => _status == SpeechStatus.speaking;
  bool get isRequestingPermission =>
      _status == SpeechStatus.requestingPermission;
  bool get isSttSupported => _service.isSttSupported;
  bool get isTtsSupported => _service.isTtsSupported;

  bool isSpeakingText(String text) => isSpeaking && _speakingText == text;

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null && _status != SpeechStatus.error) return;
    _error = null;
    if (_status == SpeechStatus.error) {
      _status = SpeechStatus.idle;
    }
    _safeNotify();
  }

  void updateTranscript(String value) {
    _transcript = value;
    _safeNotify();
  }

  Future<bool> startListening({
    String localeId = 'en_US',
    void Function(String transcript)? onTranscriptChanged,
  }) async {
    if (_isDisposed) return false;

    if (isListening) {
      await stopListening();
      return false;
    }

    // Never allow TTS playback and microphone recording simultaneously.
    if (isSpeaking) {
      await stopSpeaking();
    }

    _error = null;
    _receivedSpeechThisSession = false;
    _hadErrorThisSession = false;

    if (!_service.isSttSupported) {
      _error = SpeechError.notSupported();
      _status = SpeechStatus.error;
      _safeNotify();
      return false;
    }

    try {
      _permissionStatus = await _service.checkMicrophonePermission();
      if (_permissionStatus != SpeechPermissionStatus.granted) {
        _status = SpeechStatus.requestingPermission;
        _safeNotify();

        _permissionStatus = await _service.requestMicrophonePermission();
      }

      if (_isDisposed) return false;

      if (_permissionStatus == SpeechPermissionStatus.permanentlyDenied ||
          _permissionStatus == SpeechPermissionStatus.restricted) {
        _error = SpeechError.permissionPermanentlyDenied();
        _status = SpeechStatus.error;
        _safeNotify();
        return false;
      }

      if (_permissionStatus != SpeechPermissionStatus.granted) {
        _error = SpeechError.permissionDenied();
        _status = SpeechStatus.error;
        _safeNotify();
        return false;
      }

      _transcript = '';
      _status = SpeechStatus.listening;
      _safeNotify();

      await _service.startListening(
        localeId: localeId,
        onResult: (result) {
          if (_isDisposed) return;
          final cleaned = result.transcript.trim();
          if (cleaned.isNotEmpty) {
            _receivedSpeechThisSession = true;
            _transcript = cleaned;
            onTranscriptChanged?.call(cleaned);
            _safeNotify();
          }
        },
        onError: (speechError) {
          if (_isDisposed) return;
          _hadErrorThisSession = true;
          _error = speechError;
          _status = SpeechStatus.error;
          _safeNotify();
        },
        onDone: () {
          if (_isDisposed) return;
          if (_hadErrorThisSession) return;
          if (!_receivedSpeechThisSession || _transcript.trim().isEmpty) {
            _error = SpeechError.emptyTranscription();
            _status = SpeechStatus.error;
          } else {
            _status = SpeechStatus.idle;
          }
          _safeNotify();
        },
      );

      return _status == SpeechStatus.listening ||
          (_status == SpeechStatus.idle && _receivedSpeechThisSession);
    } catch (_) {
      if (_isDisposed) return false;
      _hadErrorThisSession = true;
      _error = SpeechError.unknown();
      _status = SpeechStatus.error;
      _safeNotify();
      return false;
    }
  }

  Future<void> stopListening() async {
    if (_isDisposed) return;
    if (!isListening) return;

    try {
      await _service.stopListening();
    } catch (_) {
      _error = SpeechError.unknown();
      _status = SpeechStatus.error;
      _safeNotify();
      return;
    }

    if (_isDisposed) return;
    if (_status == SpeechStatus.listening) {
      if (!_receivedSpeechThisSession || _transcript.trim().isEmpty) {
        _error = SpeechError.emptyTranscription();
        _status = SpeechStatus.error;
      } else {
        _status = SpeechStatus.idle;
      }
      _safeNotify();
    }
  }

  Future<void> cancelListening() async {
    if (_isDisposed) return;
    if (!isListening && !isRequestingPermission) return;

    try {
      await _service.cancelListening();
    } catch (_) {
      // Ignore cancel cleanup failures.
    }
    if (_isDisposed) return;
    _status = SpeechStatus.idle;
    _safeNotify();
  }

  Future<bool> speak(
    String text, {
    String localeId = 'en-US',
    double speechRate = 0.5,
  }) async {
    if (_isDisposed) return false;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    // Tapping play on the currently spoken utterance stops playback.
    if (isSpeaking && _speakingText == trimmed) {
      await stopSpeaking();
      return false;
    }

    // Never allow microphone recording and TTS playback simultaneously.
    if (isListening || isRequestingPermission) {
      await cancelListening();
    }

    if (isSpeaking) {
      await stopSpeaking();
    }

    _error = null;

    if (!_service.isTtsSupported) {
      _error = SpeechError.ttsUnavailable();
      _status = SpeechStatus.error;
      _speakingText = null;
      _safeNotify();
      return false;
    }

    try {
      _speakingText = trimmed;
      _status = SpeechStatus.speaking;
      _safeNotify();

      await _service.speak(
        trimmed,
        localeId: localeId,
        speechRate: speechRate,
        onStart: () {
          if (_isDisposed) return;
          _speakingText = trimmed;
          _status = SpeechStatus.speaking;
          _safeNotify();
        },
        onComplete: () {
          if (_isDisposed) return;
          if (_speakingText == trimmed) {
            _speakingText = null;
            if (_status == SpeechStatus.speaking) {
              _status = SpeechStatus.idle;
            }
            _safeNotify();
          }
        },
        onError: (speechError) {
          if (_isDisposed) return;
          _speakingText = null;
          _error = speechError;
          _status = SpeechStatus.error;
          _safeNotify();
        },
      );

      return !_hasCurrentError();
    } catch (_) {
      if (_isDisposed) return false;
      _speakingText = null;
      _error = SpeechError.ttsFailed();
      _status = SpeechStatus.error;
      _safeNotify();
      return false;
    }
  }

  bool _hasCurrentError() => _status == SpeechStatus.error && _error != null;

  Future<void> stopSpeaking() async {
    if (_isDisposed) return;
    if (!isSpeaking && _speakingText == null) return;

    try {
      await _service.stopSpeaking();
    } catch (_) {
      // Ignore stop cleanup errors.
    }
    if (_isDisposed) return;
    _speakingText = null;
    if (_status == SpeechStatus.speaking) {
      _status = SpeechStatus.idle;
    }
    _safeNotify();
  }

  Future<void> stopAll() async {
    await cancelListening();
    await stopSpeaking();
  }

  Future<bool> openAppSettings() async {
    if (_isDisposed) return false;
    try {
      return await _service.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_observerAttached) {
      try {
        WidgetsBinding.instance.removeObserver(this);
      } catch (_) {
        // Ignore if binding is already torn down.
      }
      _observerAttached = false;
    }
    _service.cancelListening();
    _service.stopSpeaking();
    if (ownsService) {
      _service.dispose();
    }
    super.dispose();
  }
}
