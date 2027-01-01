import 'package:material_ui/material_ui.dart';

import '../../roadmap/models/learning_models.dart';

class Flashcards extends StatefulWidget {
  final List<Vocabulary> words;
  const Flashcards(this.words, {super.key});
  @override
  State<Flashcards> createState() => _FlashcardsState();
}

class _FlashcardsState extends State<Flashcards> {
  int index = 0;
  bool flipped = false;
  void move(int delta) => setState(() {
    index += delta;
    flipped = false;
  });
  @override
  Widget build(BuildContext context) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Thẻ trước',
                  onPressed: index == 0 ? null : () => move(-1),
                  icon: const Icon(Icons.arrow_back),
                ),
                IconButton(
                  tooltip: 'Thẻ sau',
                  onPressed: index + 1 == widget.words.length
                      ? null
                      : () => move(1),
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
