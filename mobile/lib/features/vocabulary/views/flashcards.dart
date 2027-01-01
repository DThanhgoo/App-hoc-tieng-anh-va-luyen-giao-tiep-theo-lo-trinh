import 'package:material_ui/material_ui.dart';

import '../../roadmap/models/learning_models.dart';
import '../../speech/speech.dart';

class Flashcards extends StatefulWidget {
  final List<Vocabulary> words;
  const Flashcards(this.words, {super.key});
  @override
  State<Flashcards> createState() => _FlashcardsState();
}

class _FlashcardsState extends State<Flashcards> {
  int index = 0;
  bool flipped = false;
  late final SpeechService service;
  late final SpeechController speech;
  bool stopping = false;
  Future<void>? starting;

  @override
  void initState() {
    super.initState();
    service = resolveSpeechService(context);
    speech = SpeechController(service: service);
  }

  void pronounce() {
    if (stopping || starting != null || speech.isSpeaking) return;
    starting = playWord().whenComplete(() => starting = null);
  }

  Future<void> playWord() async {
    await speech.speak(widget.words[index].word, localeId: 'en-US');
    // Android có thể hoàn tất khởi động sau khi thẻ đã đóng.
    if (!mounted || stopping || !speech.isSpeaking) {
      await service.stopSpeaking();
    }
  }

  Future<void> stop([int delta = 0]) async {
    if (stopping) return;
    setState(() => stopping = true);
    await speech.stopSpeaking();
    await starting;
    if (!mounted) return;
    speech.clearError();
    setState(() {
      if (delta != 0) {
        index += delta;
        flipped = false;
      }
      stopping = false;
    });
  }

  @override
  void dispose() {
    // Controller dừng giọng đọc, ứng dụng vẫn sở hữu service chung.
    speech.dispose();
    super.dispose();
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
              builder: (context, _) => Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: stopping
                        ? null
                        : speech.isSpeaking
                        ? () => stop()
                        : pronounce,
                    icon: Icon(
                      speech.isSpeaking ? Icons.stop : Icons.volume_up,
                    ),
                    label: Text(
                      speech.isSpeaking ? 'Dừng phát âm' : 'Nghe phát âm',
                    ),
                  ),
                  if (speech.error != null)
                    SpeechErrorBanner(
                      error: speech.error!,
                      onRetry: pronounce,
                      onDismiss: speech.clearError,
                    ),
                ],
              ),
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
