import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';
import 'package:roadmap/features/roadmap/models/learning_models.dart';
import 'package:roadmap/features/roadmap/views/learning_page.dart';

import '../../vocabulary/views/flashcards.dart';

class LessonScreen extends StatelessWidget {
  final int lessonId;
  const LessonScreen({super.key, required this.lessonId});
  @override
  Widget build(BuildContext context) => LearningPage<LessonDetail>(
    title: 'Bài học',
    load: (repo) => repo.lesson(lessonId),
    content: (context, lesson, reload) {
      final args = LessonRouteArgs(lessonId: lesson.id);
      final heading = Theme.of(context).textTheme.titleLarge;
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            StudyHeader(lesson.title, 'TIẾNG ANH • ${lesson.level}'),
            const SizedBox(height: 16),
            Text('Từ vựng • ${lesson.words.length}', style: heading),
            if (lesson.words.isEmpty)
              const Text('Chưa có từ vựng')
            else
              OutlinedButton.icon(
                icon: const Icon(Icons.style_outlined),
                label: const Text('Ôn bằng thẻ từ'),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => Flashcards(lesson.words),
                ),
              ),
            for (final word in lesson.words)
              Card(
                child: ListTile(
                  title: Text(word.word),
                  subtitle: Text('${word.meaning}\n${word.example}'),
                ),
              ),
            const SizedBox(height: 16),
            Text('Ngữ pháp và mẫu câu', style: heading),
            if (lesson.grammar.isEmpty) const Text('Chưa có ngữ pháp'),
            for (final point in lesson.grammar)
              Card(
                child: ListTile(
                  title: Text(point.title),
                  subtitle: Text('${point.explanation}\n${point.example}'),
                ),
              ),
            const SizedBox(height: 16),
            if (lesson.hasListening)
              OutlinedButton.icon(
                icon: const Icon(Icons.headphones),
                label: const Text('Luyện nghe'),
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.listening,
                  arguments: args,
                ),
              ),
            if (lesson.hasQuiz)
              PrimaryButton(
                text: 'Làm trắc nghiệm',
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.quiz,
                  arguments: args,
                ),
              ),
          ],
        ),
      );
    },
  );
}
