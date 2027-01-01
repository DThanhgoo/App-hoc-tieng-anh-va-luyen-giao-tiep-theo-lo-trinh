import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/app.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/speech/speech.dart';

class _FakePermissionGateway implements MicrophonePermissionGateway {
  SpeechPermissionStatus status;
  SpeechPermissionStatus requestResult = SpeechPermissionStatus.granted;
  bool openSettingsResult = true;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  _FakePermissionGateway({this.status = SpeechPermissionStatus.unknown});

  @override
  Future<SpeechPermissionStatus> checkStatus() async => status;

  @override
  Future<SpeechPermissionStatus> request() async {
    requestCalls++;
    status = requestResult;
    return status;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCalls++;
    return openSettingsResult;
  }
}

class _FakeSttAdapter implements SttEngineAdapter {
  bool initializeResult = true;
  bool throwMissingPlugin;
  bool _listening = false;
  int initCalls = 0;
  int listenCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  String? lastLocale;

  void Function(String errorMessage, bool permanent)? _onError;
  void Function(String status)? _onStatus;
  void Function(String words, bool finalResult)? _onResult;

  _FakeSttAdapter({this.throwMissingPlugin = false});

  @override
  bool get isListening => _listening;

  @override
  Future<bool> initialize({
    required void Function(String errorMessage, bool permanent) onError,
    required void Function(String status) onStatus,
  }) async {
    initCalls++;
    if (throwMissingPlugin) {
      throw MissingPluginException('No STT plugin');
    }
    _onError = onError;
    _onStatus = onStatus;
    return initializeResult;
  }

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String words, bool finalResult) onResult,
  }) async {
    listenCalls++;
    lastLocale = localeId;
    _listening = true;
    _onResult = onResult;
  }

  void emitResult(String words, {bool isFinal = false}) {
    _onResult?.call(words, isFinal);
    if (isFinal) {
      _listening = false;
    }
  }

  void emitError(String message, {bool permanent = false}) {
    _listening = false;
    _onError?.call(message, permanent);
  }

  void emitStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _listening = false;
    }
    _onStatus?.call(status);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    _listening = false;
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    _listening = false;
  }
}

class _FakeTtsAdapter implements TtsEngineAdapter {
  final Set<String> availableLocales;
  bool speakResult = true;
  bool throwMissingPlugin = false;
  int speakCalls = 0;
  int stopCalls = 0;
  String? selectedLanguage;
  String? lastSpokenText;
  double? lastSpeechRate;

  VoidCallback? _onStart;
  VoidCallback? _onComplete;
  void Function(dynamic message)? _onError;

  _FakeTtsAdapter({Set<String>? availableLocales})
    : availableLocales = availableLocales ?? {'en-US', 'en-GB', 'en'};

  @override
  void setHandlers({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required void Function(dynamic message) onError,
  }) {
    _onStart = onStart;
    _onComplete = onComplete;
    _onError = onError;
  }

  @override
  Future<bool> isLanguageAvailable(String localeId) async {
    if (throwMissingPlugin) {
      throw MissingPluginException('No TTS plugin');
    }
    return availableLocales.contains(localeId);
  }

  @override
  Future<void> setLanguage(String localeId) async {
    selectedLanguage = localeId;
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    lastSpeechRate = rate;
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setPitch(double pitch) async {}

  @override
  Future<bool> speak(String text) async {
    speakCalls++;
    lastSpokenText = text;
    if (speakResult) {
      _onStart?.call();
    }
    return speakResult;
  }

  void completePlayback() {
    _onComplete?.call();
  }

  void failPlayback(String message) {
    _onError?.call(message);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

void main() {
  group('AndroidSpeechService (CV-05, CV-06, CV-08)', () {
    test(
      'enforces mutual exclusion between TTS and STT at service layer',
      () async {
        final stt = _FakeSttAdapter();
        final tts = _FakeTtsAdapter();
        final perms = _FakePermissionGateway(
          status: SpeechPermissionStatus.granted,
        );
        final service = AndroidSpeechService(
          sttAdapter: stt,
          ttsAdapter: tts,
          permissionGateway: perms,
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        // Start TTS first, then start STT -> TTS must stop before STT starts.
        await service.speak('Hello learner', localeId: 'en-US');
        expect(tts.speakCalls, 1);

        final transcripts = <String>[];
        await service.startListening(
          localeId: 'en_US',
          onResult: (r) => transcripts.add(r.transcript),
          onError: (_) {},
        );
        expect(tts.stopCalls, 1);
        expect(stt.listenCalls, 1);
        expect(stt.lastLocale, 'en_US');

        stt.emitResult('Good morning', isFinal: false);
        expect(transcripts, ['Good morning']);

        // Start TTS while STT is active -> STT must cancel before TTS speaks.
        final cancelCountBeforeSpeak = stt.cancelCalls;
        await service.speak('Nice to meet you', localeId: 'en-US');
        expect(stt.cancelCalls, cancelCountBeforeSpeak + 1);
        expect(stt.isListening, isFalse);
        expect(tts.speakCalls, 2);
        expect(tts.lastSpokenText, 'Nice to meet you');
      },
    );

    test(
      'falls back from en-US to en-GB when en-US voice is unavailable',
      () async {
        final tts = _FakeTtsAdapter(availableLocales: {'en-GB'});
        final service = AndroidSpeechService(
          sttAdapter: _FakeSttAdapter(),
          ttsAdapter: tts,
          permissionGateway: _FakePermissionGateway(),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        var completed = false;
        await service.speak(
          'Vocabulary word',
          localeId: 'en-US',
          onComplete: () => completed = true,
        );

        expect(tts.selectedLanguage, 'en-GB');
        expect(tts.speakCalls, 1);
        tts.completePlayback();
        expect(completed, isTrue);
      },
    );

    test(
      'reports ttsUnavailable cleanly when no English voice exists',
      () async {
        final tts = _FakeTtsAdapter(availableLocales: {});
        final service = AndroidSpeechService(
          sttAdapter: _FakeSttAdapter(),
          ttsAdapter: tts,
          permissionGateway: _FakePermissionGateway(),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        SpeechError? receivedError;
        await service.speak('Hello', onError: (err) => receivedError = err);

        expect(receivedError, isNotNull);
        expect(receivedError!.type, SpeechErrorType.ttsUnavailable);
        expect(service.isTtsSupported, isFalse);
      },
    );

    test(
      'maps Android STT error messages and MissingPluginException safely',
      () async {
        expect(
          AndroidSpeechService.mapSttErrorMessage('error_network').type,
          SpeechErrorType.offline,
        );
        expect(
          AndroidSpeechService.mapSttErrorMessage('error_permission').type,
          SpeechErrorType.permissionDenied,
        );
        expect(
          AndroidSpeechService.mapSttErrorMessage('error_no_match').type,
          SpeechErrorType.emptyTranscription,
        );
        expect(
          AndroidSpeechService.mapSttErrorMessage('error_busy').type,
          SpeechErrorType.busy,
        );

        final stt = _FakeSttAdapter(throwMissingPlugin: true);
        final service = AndroidSpeechService(
          sttAdapter: stt,
          ttsAdapter: _FakeTtsAdapter(),
          permissionGateway: _FakePermissionGateway(),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        SpeechError? captured;
        await service.startListening(
          onResult: (_) {},
          onError: (err) => captured = err,
        );
        expect(captured?.type, SpeechErrorType.notSupported);
        expect(service.isSttSupported, isFalse);
      },
    );

    test(
      'stops active STT and TTS when app moves to background lifecycle state',
      () async {
        final stt = _FakeSttAdapter();
        final tts = _FakeTtsAdapter();
        final service = AndroidSpeechService(
          sttAdapter: stt,
          ttsAdapter: tts,
          permissionGateway: _FakePermissionGateway(
            status: SpeechPermissionStatus.granted,
          ),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        await service.speak('Practice sentence');
        service.didChangeAppLifecycleState(AppLifecycleState.paused);

        expect(stt.cancelCalls, greaterThanOrEqualTo(1));
        expect(tts.stopCalls, greaterThanOrEqualTo(1));
      },
    );

    test(
      'handles STT runtime error callback from Android engine cleanly',
      () async {
        final stt = _FakeSttAdapter();
        final service = AndroidSpeechService(
          sttAdapter: stt,
          ttsAdapter: _FakeTtsAdapter(),
          permissionGateway: _FakePermissionGateway(
            status: SpeechPermissionStatus.granted,
          ),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(service.dispose);

        SpeechError? error;
        await service.startListening(
          onResult: (_) {},
          onError: (e) => error = e,
        );

        stt.emitError('error_network', permanent: false);
        expect(error?.type, SpeechErrorType.offline);
      },
    );
  });

  group('Shared SpeechService integration (app.dart & Flashcard contract)', () {
    testWidgets(
      'EnglishLearningApp registers shared SpeechService accessible by Flashcard & Listening',
      (tester) async {
        final fakeTts = _FakeTtsAdapter();
        final sharedService = AndroidSpeechService(
          sttAdapter: _FakeSttAdapter(),
          ttsAdapter: fakeTts,
          permissionGateway: _FakePermissionGateway(),
          sttSupportedOverride: true,
          ttsSupportedOverride: true,
          observeLifecycle: false,
        );
        addTearDown(sharedService.dispose);

        await tester.pumpWidget(
          EnglishLearningApp(
            config: AppConfig.dev(),
            customAuthRepository: StubAuthRepository(),
            customSpeechService: sharedService,
          ),
        );
        await tester.pumpAndSettle();

        // Verify any child screen (e.g. Listening or Trí's Flashcard) resolves the
        // registered shared SpeechService cleanly without duplicating plugins.
        final element = tester.element(find.byType(MaterialApp));
        final resolved = resolveSpeechService(element);
        expect(identical(resolved, sharedService), isTrue);

        final flashcardTtsController = SpeechController(service: resolved);
        addTearDown(flashcardTtsController.dispose);

        final ok = await flashcardTtsController.speak(
          'hello',
          localeId: 'en-US',
        );
        expect(ok, isTrue);
        expect(fakeTts.lastSpokenText, 'hello');
        expect(fakeTts.selectedLanguage, 'en-US');
      },
    );

    testWidgets(
      'EnglishLearningApp registers default AndroidSpeechService without crashing on startup',
      (tester) async {
        await tester.pumpWidget(
          EnglishLearningApp(
            config: AppConfig.dev(),
            customAuthRepository: StubAuthRepository(),
          ),
        );
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(MaterialApp));
        final provided = Provider.of<SpeechService>(element, listen: false);
        expect(provided, isA<AndroidSpeechService>());
      },
    );
  });
}
