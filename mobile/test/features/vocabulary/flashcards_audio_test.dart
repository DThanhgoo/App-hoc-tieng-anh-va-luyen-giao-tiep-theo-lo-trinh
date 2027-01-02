import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/roadmap/models/learning_models.dart';
import 'package:roadmap/features/speech/speech.dart';
import 'package:roadmap/features/vocabulary/services/vocabulary_audio_playback.dart';
import 'package:roadmap/features/vocabulary/views/flashcards.dart';

class FakeVocabularyAudioPlayback implements VocabularyAudioPlayback {
  final StreamController<bool> _states = StreamController<bool>.broadcast(
    sync: true,
  );
  final List<String> playedWords = [];
  bool available;
  int stopCallCount = 0;
  int disposeCallCount = 0;

  FakeVocabularyAudioPlayback({this.available = true});

  @override
  Stream<bool> get playbackChanges => _states.stream;

  @override
  Future<bool> play(String word) async {
    playedWords.add(word);
    if (available) _states.add(true);
    return available;
  }

  @override
  Future<bool> stop() async {
    stopCallCount++;
    _states.add(false);
    return true;
  }

  @override
  Future<void> dispose() async {
    disposeCallCount++;
    await _states.close();
  }
}

Vocabulary word(int id, String value) => Vocabulary.fromJson({
  'id': id,
  'word': value,
  'meaningVi': 'nghĩa',
  'example': 'An example.',
});

void main() {
  Future<void> show(
    WidgetTester tester, {
    required FakeVocabularyAudioPlayback audio,
    required MockSpeechService speech,
  }) async {
    await tester.pumpWidget(
      Provider<SpeechService>.value(
        value: speech,
        child: MaterialApp(
          home: Flashcards([
            word(1, 'book'),
            word(2, 'hello'),
          ], audioPlayback: audio),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAudio(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Nghe phát âm'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'plays local audio and stops it on card change, app pause, and dispose',
    (tester) async {
      final audio = FakeVocabularyAudioPlayback();
      final speech = MockSpeechService();
      await show(tester, audio: audio, speech: speech);

      await tapAudio(tester);
      await tester.pumpAndSettle();
      expect(audio.playedWords, ['book']);
      expect(speech.speakCallCount, 0);

      await tester.tap(find.byTooltip('Thẻ sau'));
      await tester.pumpAndSettle();
      expect(audio.stopCallCount, 1);
      expect(find.text('Thẻ 2/2'), findsOneWidget);

      await tapAudio(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(audio.stopCallCount, 2);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tapAudio(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(audio.stopCallCount, 3);
      expect(audio.disposeCallCount, 1);
    },
  );

  testWidgets('falls back to SpeechService when no local audio exists', (
    tester,
  ) async {
    final audio = FakeVocabularyAudioPlayback(available: false);
    final speech = MockSpeechService();
    await show(tester, audio: audio, speech: speech);

    await tapAudio(tester);

    expect(audio.playedWords, ['book']);
    expect(speech.speakCallCount, 1);
    expect(speech.lastSpokenText, 'book');
    expect(speech.lastSpokenLocale, 'en-US');
  });

  testWidgets('resets playback button when fallback TTS completes', (
    tester,
  ) async {
    final audio = FakeVocabularyAudioPlayback(available: false);
    final speech = MockSpeechService(autoCompleteTts: false);
    await show(tester, audio: audio, speech: speech);

    await tapAudio(tester);
    expect(find.text('Dừng'), findsOneWidget);
    expect(speech.isCurrentlySpeaking, isTrue);

    speech.completeSpeakingManually();
    await tester.pumpAndSettle();
    expect(find.text('Nghe'), findsOneWidget);
    expect(find.text('Dừng'), findsNothing);

    await tapAudio(tester);
    expect(speech.speakCallCount, 2);
    expect(find.text('Dừng'), findsOneWidget);
    speech.completeSpeakingManually();
    await tester.pumpAndSettle();
    expect(find.text('Nghe'), findsOneWidget);
  });

  testWidgets('uses compact audio and navigation controls on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await show(
      tester,
      audio: FakeVocabularyAudioPlayback(),
      speech: MockSpeechService(),
    );
    expect(find.text('Tiếp theo'), findsOneWidget);

    final audioButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byTooltip('Nghe phát âm'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(
      audioButton.style?.backgroundColor?.resolve({}),
      AppColors.primaryContainer,
    );
    expect(audioButton.style?.shape?.resolve({}), isA<StadiumBorder>());

    final nextButton = tester.widget<FilledButton>(
      find.descendant(
        of: find.byTooltip('Thẻ sau'),
        matching: find.byType(FilledButton),
      ),
    );
    final nextRow = nextButton.child! as Row;
    expect(nextRow.children.last, isA<Icon>());
    expect(
      (nextButton.style?.shape?.resolve(
        {},
      ) as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(12),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('book'));
    await tester.pumpAndSettle();
    final meaning = tester.widget<Text>(find.text('nghĩa'));
    expect(meaning.style?.color, AppColors.primary);
    expect(tester.takeException(), isNull);
  });
}
