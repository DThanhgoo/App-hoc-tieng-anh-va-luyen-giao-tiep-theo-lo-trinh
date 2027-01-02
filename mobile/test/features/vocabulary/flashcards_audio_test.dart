import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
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

  testWidgets(
    'plays local audio and stops it on card change, app pause, and dispose',
    (tester) async {
      final audio = FakeVocabularyAudioPlayback();
      final speech = MockSpeechService();
      await show(tester, audio: audio, speech: speech);

      await tester.tap(find.text('Nghe phát âm'));
      await tester.pumpAndSettle();
      expect(audio.playedWords, ['book']);
      expect(speech.speakCallCount, 0);

      await tester.tap(find.byTooltip('Thẻ sau'));
      await tester.pumpAndSettle();
      expect(audio.stopCallCount, 1);
      expect(find.text('Thẻ 2/2'), findsOneWidget);

      await tester.tap(find.text('Nghe phát âm'));
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(audio.stopCallCount, 2);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nghe phát âm'));
      await tester.pumpAndSettle();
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

    await tester.tap(find.text('Nghe phát âm'));
    await tester.pumpAndSettle();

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

    await tester.tap(find.text('Nghe phát âm'));
    await tester.pumpAndSettle();
    expect(find.text('Dừng phát âm'), findsOneWidget);
    expect(speech.isCurrentlySpeaking, isTrue);

    speech.completeSpeakingManually();
    await tester.pumpAndSettle();
    expect(find.text('Nghe phát âm'), findsOneWidget);
    expect(find.text('Dừng phát âm'), findsNothing);

    await tester.tap(find.text('Nghe phát âm'));
    await tester.pumpAndSettle();
    expect(speech.speakCallCount, 2);
    expect(find.text('Dừng phát âm'), findsOneWidget);
    speech.completeSpeakingManually();
    await tester.pumpAndSettle();
    expect(find.text('Nghe phát âm'), findsOneWidget);
  });
}
