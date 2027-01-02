import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../roadmap/models/learning_models.dart';
import '../../speech/speech.dart';
import '../services/vocabulary_audio_playback.dart';

class Flashcards extends StatefulWidget {
  final List<Vocabulary> words;
  final VocabularyAudioPlayback? audioPlayback;

  const Flashcards(this.words, {super.key, this.audioPlayback});

  @override
  State<Flashcards> createState() => _FlashcardsState();
}

class _FlashcardsState extends State<Flashcards> with WidgetsBindingObserver {
  int index = 0;
  bool flipped = false;
  late final SpeechService service;
  late final SpeechController speech;
  VocabularyAudioPlayback? audioPlayback;
  StreamSubscription<bool>? audioSubscription;
  bool stopping = false;
  bool audioStarting = false;
  bool audioPlaying = false;
  String? audioError;
  int playbackGeneration = 0;
  Future<void>? starting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    service = resolveSpeechService(context);
    speech = SpeechController(service: service);
    if (widget.words.isNotEmpty || widget.audioPlayback != null) {
      audioPlayback =
          widget.audioPlayback ?? AudioplayersVocabularyAudioPlayback();
      audioSubscription = audioPlayback!.playbackChanges.listen(
        (playing) {
          if (!mounted) return;
          setState(() => audioPlaying = playing);
        },
        onError: (Object _) {
          if (!mounted) return;
          setState(() => audioError = 'Không thể phát bản ghi âm thanh.');
        },
      );
    }
  }

  void pronounce() {
    if (stopping || starting != null || speech.isSpeaking || audioPlaying) {
      return;
    }
    final generation = playbackGeneration;
    setState(() {
      audioStarting = true;
      audioError = null;
    });
    starting = finishPronunciation(playWord(generation));
  }

  Future<void> finishPronunciation(Future<void> playback) async {
    try {
      await playback;
    } finally {
      starting = null;
      if (mounted) setState(() => audioStarting = false);
    }
  }

  Future<void> playWord(int generation) async {
    final word = widget.words[index].word;
    final played = await audioPlayback?.play(word) ?? false;
    if (!mounted || stopping || generation != playbackGeneration) {
      if (played) await stopAudio();
      return;
    }
    if (played) {
      setState(() => audioPlaying = true);
      return;
    }

    await speech.speak(word, localeId: 'en-US');
    // Android có thể hoàn tất khởi động sau khi thẻ đã đóng.
    if (!mounted ||
        stopping ||
        generation != playbackGeneration ||
        !speech.isSpeaking) {
      await service.stopSpeaking();
    }
  }

  Future<void> stopAudio() async {
    final player = audioPlayback;
    if (player == null) return;
    final stopped = await player.stop();
    if (!stopped && mounted) {
      setState(() => audioError = 'Không thể dừng bản ghi âm thanh.');
    }
  }

  Future<void> stop([int delta = 0]) async {
    if (stopping) return;
    setState(() => stopping = true);
    playbackGeneration++;
    if (audioPlaying || audioStarting) await stopAudio();
    await speech.stopSpeaking();
    await starting;
    if (!mounted) return;
    speech.clearError();
    setState(() {
      if (delta != 0) {
        index += delta;
        flipped = false;
      }
      audioPlaying = false;
      stopping = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final subscription = audioSubscription;
    if (subscription != null) unawaited(subscription.cancel());
    unawaited(disposeAudio());
    speech.dispose();
    super.dispose();
  }

  Future<void> disposeAudio() async {
    final player = audioPlayback;
    if (player == null) return;
    await player.stop();
    await player.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.words.isEmpty) {
      return const SafeArea(
        child: Material(
          child: ListTile(
            title: Text('Chưa có từ vựng'),
            trailing: CloseButton(),
          ),
        ),
      );
    }
    final word = widget.words[index];
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Thẻ ${index + 1}/${widget.words.length}',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                const CloseButton(),
              ],
            ),
            Card(
              color: flipped
                  ? theme.colorScheme.secondaryContainer
                  : theme.colorScheme.primaryContainer,
              child: InkWell(
                onTap: () => setState(() => flipped = !flipped),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 56,
                    horizontal: 20,
                  ),
                  child: Column(
                    children: [
                      Text(
                        flipped ? word.meaning : word.word,
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      if (flipped)
                        Text(word.example, textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      const Text('Chạm để lật thẻ'),
                    ],
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: speech,
              builder: (context, _) {
                final playing = audioPlaying || speech.isSpeaking;
                final playbackActive = playing || audioStarting;
                return Column(
                  children: [
                    OutlinedButton.icon(
                      onPressed: stopping
                          ? null
                          : playbackActive
                          ? () => stop()
                          : pronounce,
                      icon: Icon(playbackActive ? Icons.stop : Icons.volume_up),
                      label: Text(
                        playing
                            ? 'Dừng phát âm'
                            : audioStarting
                            ? 'Đang tải âm thanh'
                            : 'Nghe phát âm',
                      ),
                    ),
                    if (audioError != null)
                      Text(
                        audioError!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    if (speech.error != null)
                      SpeechErrorBanner(
                        error: speech.error!,
                        onRetry: pronounce,
                        onDismiss: speech.clearError,
                      ),
                  ],
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Thẻ trước',
                  onPressed: stopping || index == 0 ? null : () => stop(-1),
                  icon: const Icon(Icons.arrow_back),
                ),
                IconButton(
                  tooltip: 'Thẻ sau',
                  onPressed: stopping || index + 1 == widget.words.length
                      ? null
                      : () => stop(1),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
