import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../roadmap/models/learning_models.dart';
import '../../speech/speech.dart';
import '../services/vocabulary_audio_playback.dart';

class Flashcards extends StatefulWidget {
  final List<Vocabulary> words;
  final String? lessonTitle;
  final String? level;
  final VocabularyAudioPlayback? audioPlayback;

  const Flashcards(
    this.words, {
    super.key,
    this.lessonTitle,
    this.level,
    this.audioPlayback,
  });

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

  Future<void> complete() async {
    await stop();
    if (mounted) Navigator.maybePop(context);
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
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Thẻ từ vựng'),
          leading: const CloseButton(),
        ),
        body: const SafeArea(child: Center(child: Text('Chưa có từ vựng'))),
      );
    }
    final word = widget.words[index];
    final theme = Theme.of(context);
    final lessonDetails = [
      if (widget.lessonTitle?.trim().isNotEmpty ?? false)
        widget.lessonTitle!.trim(),
      if (widget.level?.trim().isNotEmpty ?? false) widget.level!.trim(),
    ].join(' • ');
    final isLastCard = index == widget.words.length - 1;
    final isCompactWidth = MediaQuery.sizeOf(context).width < 360;
    final nextCardLabel = isCompactWidth ? 'Tiếp theo' : 'Thẻ tiếp theo';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Quay lại',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back),
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.outline),
                      shape: const CircleBorder(),
                      fixedSize: const Size(48, 48),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Thẻ từ vựng',
                          style: theme.textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        if (lessonDetails.isNotEmpty)
                          Text(
                            lessonDetails,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        'Thẻ ${index + 1}/${widget.words.length}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (index + 1) / widget.words.length,
                  minHeight: 8,
                  backgroundColor: AppColors.mutedSurface,
                  color: AppColors.secondary,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    margin: EdgeInsets.zero,
                    color: AppColors.surface,
                    child: InkWell(
                      onTap: () => setState(() => flipped = !flipped),
                      borderRadius: BorderRadius.circular(16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 340),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      flipped ? 'Nghĩa tiếng Việt' : 'Từ vựng',
                                      style: theme.textTheme.labelMedium,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    flipped ? 'Mặt sau' : 'Mặt trước',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: AppColors.onSecondaryContainer,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 40),
                              if (flipped) ...[
                                Text(
                                  word.meaning,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.mutedSurface,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Câu ví dụ',
                                        style: theme.textTheme.labelMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        word.example,
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ] else ...[
                                Text(
                                  word.word,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              Center(
                                child: ListenableBuilder(
                                  listenable: speech,
                                  builder: (context, _) {
                                    final playing =
                                        audioPlaying || speech.isSpeaking;
                                    final playbackActive =
                                        playing || audioStarting;
                                    final label = playing
                                        ? 'Dừng'
                                        : audioStarting
                                        ? 'Tải...'
                                        : 'Nghe';
                                    return Tooltip(
                                      message: playing
                                          ? 'Dừng phát âm'
                                          : 'Nghe phát âm',
                                      child: FilledButton.icon(
                                        onPressed: stopping
                                            ? null
                                            : playbackActive
                                            ? () => stop()
                                            : pronounce,
                                        icon: Icon(
                                          playbackActive
                                              ? Icons.stop
                                              : Icons.volume_up,
                                          size: 18,
                                        ),
                                        label: Text(label),
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 40),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          backgroundColor:
                                              AppColors.primaryContainer,
                                          foregroundColor: AppColors.primary,
                                          shape: const StadiumBorder(),
                                          textStyle: theme.textTheme.labelLarge,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 48),
                              if (audioError != null)
                                Text(
                                  audioError!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              if (speech.error != null)
                                SpeechErrorBanner(
                                  error: speech.error!,
                                  onRetry: pronounce,
                                  onDismiss: speech.clearError,
                                ),
                              const SizedBox(height: 16),
                              Text(
                                'Chạm để lật thẻ',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: stopping
                      ? null
                      : () => setState(() => flipped = !flipped),
                  icon: const Icon(Icons.flip_outlined),
                  label: const Text('Lật thẻ'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Tooltip(
                  message: isLastCard ? 'Hoàn thành' : 'Thẻ sau',
                  child: FilledButton(
                    onPressed: stopping
                        ? null
                        : isLastCard
                        ? complete
                        : () => stop(1),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            isLastCard ? 'Hoàn thành' : nextCardLabel,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isLastCard
                              ? Icons.check_rounded
                              : Icons.arrow_forward,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
