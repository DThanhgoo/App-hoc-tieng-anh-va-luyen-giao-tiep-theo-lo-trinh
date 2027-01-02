import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/theme/app_theme.dart';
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
      final theme = Theme.of(context);
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    lesson.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Text(
                      lesson.level,
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Từ vựng trọng tâm',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (lesson.words.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.style_outlined),
                    label: const Text('Học thẻ từ vựng'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        fullscreenDialog: true,
                        builder: (_) => Flashcards(
                          lesson.words,
                          lessonTitle: lesson.title,
                          level: lesson.level,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (lesson.words.isEmpty)
              const Text('Chưa có từ vựng')
            else ...[
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, word) in lesson.words.indexed) ...[
                        if (index > 0)
                          const Divider(
                            height: 1,
                            thickness: 0.5,
                            color: AppColors.outline,
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                word.word,
                                textAlign: TextAlign.start,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                word.meaning,
                                textAlign: TextAlign.start,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                word.example,
                                textAlign: TextAlign.start,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text('Giải thích ngữ pháp', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (lesson.grammar.isEmpty)
              const Text('Chưa có nội dung ngữ pháp')
            else
              for (final point in lesson.grammar)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          point.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(point.explanation),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(point.example),
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            Text('Thực hành bài học', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (lesson.hasListening)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.headphones_outlined),
                  title: const Text('Luyện nghe'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.listening,
                    arguments: args,
                  ),
                ),
              ),
            if (lesson.hasQuiz)
              PrimaryButton(
                text: 'Kiểm tra bài học',
                icon: Icons.quiz_outlined,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.quiz,
                  arguments: args,
                ),
              ),
            if (!lesson.hasListening && !lesson.hasQuiz)
              const Text('Bài học chưa có hoạt động luyện tập.'),
          ],
        ),
      );
    },
  );
}
