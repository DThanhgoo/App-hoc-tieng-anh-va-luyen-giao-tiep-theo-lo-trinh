import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/features/speech/speech.dart';

void main() {
  group('SpeechController (CV-05, CV-06, CV-08)', () {
    test('requests microphone permission on demand and delivers editable transcript', () async {
      final service = MockSpeechService(
        currentPermission: SpeechPermissionStatus.unknown,
        requestedPermissionResult: SpeechPermissionStatus.granted,
        simulatedTranscript: 'Could I have a coffee please',
        autoCompleteStt: true,
      );
      final controller = SpeechController(service: service);
      addTearDown(controller.dispose);

      String? capturedTranscript;
      final started = await controller.startListening(
        localeId: 'en_US',
        onTranscriptChanged: (text) => capturedTranscript = text,
      );

      expect(started, isTrue);
      expect(service.requestPermissionCallCount, 1);
      expect(service.lastListeningLocale, 'en_US');
      expect(capturedTranscript, 'Could I have a coffee please');
      expect(controller.transcript, 'Could I have a coffee please');
      expect(controller.hasError, isFalse);
    });

    test(
      'stops TTS before starting STT so both never run simultaneously',
      () async {
        final service = MockSpeechService(
          currentPermission: SpeechPermissionStatus.granted,
          autoCompleteTts: false,
          autoCompleteStt: false,
        );
        final controller = SpeechController(service: service);
        addTearDown(controller.dispose);

        await controller.speak('Hello world');
        expect(controller.isSpeaking, isTrue);
        expect(service.isCurrentlySpeaking, isTrue);

        await controller.startListening();
        expect(service.stopSpeakingCallCount, 1);
        expect(controller.isSpeaking, isFalse);
        expect(controller.isListening, isTrue);
      },
    );

    test(
      'cancels STT before starting TTS so both never run simultaneously',
      () async {
        final service = MockSpeechService(
          currentPermission: SpeechPermissionStatus.granted,
          autoCompleteTts: false,
          autoCompleteStt: false,
        );
        final controller = SpeechController(service: service);
        addTearDown(controller.dispose);

        await controller.startListening();
        expect(controller.isListening, isTrue);

        await controller.speak('Good morning');
        expect(service.cancelListeningCallCount, 1);
        expect(controller.isListening, isFalse);
        expect(controller.isSpeaking, isTrue);
        expect(service.lastSpokenText, 'Good morning');
        expect(service.lastSpokenLocale, 'en-US');
      },
    );

    test('tapping speak on currently spoken text stops playback', () async {
      final service = MockSpeechService(autoCompleteTts: false);
      final controller = SpeechController(service: service);
      addTearDown(controller.dispose);

      await controller.speak('Hello there');
      expect(controller.isSpeakingText('Hello there'), isTrue);

      await controller.speak('Hello there');
      expect(controller.isSpeaking, isFalse);
      expect(service.stopSpeakingCallCount, 1);
    });

    test('handles denied microphone permission without crashing', () async {
      final service = MockSpeechService(
        currentPermission: SpeechPermissionStatus.unknown,
        requestedPermissionResult: SpeechPermissionStatus.denied,
      );
      final controller = SpeechController(service: service);
      addTearDown(controller.dispose);

      final started = await controller.startListening();
      expect(started, isFalse);
      expect(controller.hasError, isTrue);
      expect(controller.error!.type, SpeechErrorType.permissionDenied);
      expect(controller.error!.canRetry, isTrue);
      expect(service.startListeningCallCount, 0);
    });

    test('handles permanently denied microphone permission with open settings option', () async {
      final service = MockSpeechService(
        currentPermission: SpeechPermissionStatus.unknown,
        requestedPermissionResult: SpeechPermissionStatus.permanentlyDenied,
      );
      final controller = SpeechController(service: service);
      addTearDown(controller.dispose);

      final started = await controller.startListening();
      expect(started, isFalse);
      expect(
        controller.error!.type,
        SpeechErrorType.permissionPermanentlyDenied,
      );
      expect(controller.error!.canOpenSettings, isTrue);

      final opened = await controller.openAppSettings();
      expect(opened, isTrue);
      expect(service.openSettingsCallCount, 1);
    });

    test('handles unsupported STT and unavailable TTS gracefully', () async {
      const service = UnavailableSpeechService();
      final controller = SpeechController(service: service);
      addTearDown(controller.dispose);

      final sttOk = await controller.startListening();
      expect(sttOk, isFalse);
      expect(controller.error!.type, SpeechErrorType.notSupported);

      final ttsOk = await controller.speak('Hello');
      expect(ttsOk, isFalse);
      expect(controller.error!.type, SpeechErrorType.ttsUnavailable);
    });

    test('handles offline STT error and empty transcription cleanly', () async {
      final offlineService = MockSpeechService(
        currentPermission: SpeechPermissionStatus.granted,
        simulatedSttError: SpeechError.offline(),
      );
      final offlineController = SpeechController(service: offlineService);
      addTearDown(offlineController.dispose);

      await offlineController.startListening();
      expect(offlineController.error!.type, SpeechErrorType.offline);
      expect(offlineController.error!.canRetry, isTrue);

      final emptyService = MockSpeechService(
        currentPermission: SpeechPermissionStatus.granted,
        simulatedTranscript: '',
        autoCompleteStt: true,
      );
      final emptyController = SpeechController(service: emptyService);
      addTearDown(emptyController.dispose);

      await emptyController.startListening();
      expect(emptyController.error!.type, SpeechErrorType.emptyTranscription);
    });

    test('dispose stops active speech safely', () async {
      final service = MockSpeechService(
        currentPermission: SpeechPermissionStatus.granted,
        autoCompleteStt: false,
      );
      final controller = SpeechController(service: service, ownsService: true);

      await controller.startListening();
      controller.dispose();

      expect(service.cancelListeningCallCount, 1);
      expect(service.stopSpeakingCallCount, 1);
      expect(service.disposeCallCount, 1);
    });

    test(
      'resets listening and speaking UI state when app pauses to background',
      () async {
        final service = MockSpeechService(
          currentPermission: SpeechPermissionStatus.granted,
          autoCompleteStt: false,
          autoCompleteTts: false,
        );
        final controller = SpeechController(service: service);
        addTearDown(controller.dispose);

        await controller.startListening();
        expect(controller.isListening, isTrue);

        controller.didChangeAppLifecycleState(AppLifecycleState.paused);
        await Future<void>.delayed(Duration.zero);

        expect(controller.isListening, isFalse);
        expect(controller.status, SpeechStatus.idle);
        expect(service.cancelListeningCallCount, greaterThanOrEqualTo(1));

        await controller.speak('Hello background test');
        expect(controller.isSpeaking, isTrue);

        controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
        await Future<void>.delayed(Duration.zero);

        expect(controller.isSpeaking, isFalse);
        expect(controller.status, SpeechStatus.idle);
        expect(service.stopSpeakingCallCount, greaterThanOrEqualTo(1));
      },
    );

    test(
      'resets listening and speaking UI state when app pauses to background',
      () async {
        final service = MockSpeechService(
          currentPermission: SpeechPermissionStatus.granted,
          autoCompleteStt: false,
          autoCompleteTts: false,
        );
        final controller = SpeechController(service: service);
        addTearDown(controller.dispose);

        await controller.startListening();
        expect(controller.isListening, isTrue);

        controller.didChangeAppLifecycleState(AppLifecycleState.paused);
        await Future<void>.delayed(Duration.zero);

        expect(controller.isListening, isFalse);
        expect(controller.status, SpeechStatus.idle);
        expect(service.cancelListeningCallCount, greaterThanOrEqualTo(1));

        await controller.speak('Hello background test');
        expect(controller.isSpeaking, isTrue);

        controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
        await Future<void>.delayed(Duration.zero);

        expect(controller.isSpeaking, isFalse);
        expect(controller.status, SpeechStatus.idle);
        expect(service.stopSpeakingCallCount, greaterThanOrEqualTo(1));
      },
    );
  });
}
