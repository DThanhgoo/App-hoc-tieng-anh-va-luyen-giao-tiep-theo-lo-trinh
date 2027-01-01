import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';
import 'package:roadmap/features/roadmap/models/learning_models.dart';
import 'package:roadmap/features/roadmap/views/learning_page.dart';

import '../../../core/widgets/empty_view.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) => LearningPage<ProgressSummary>(
    title: 'Tiến độ học tập',
    load: (repo) => repo.summary(),
    content: (context, summary, reload) {
      final p = summary.progress;
      final map = summary.map;
      final next = map?.next;
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (p.total == 0)
              const EmptyView(title: 'Chưa có bài học')
            else ...[
              StudyHeader(
                '${p.percentage}% hoàn thành',
                'TRÌNH ĐỘ ${p.level}',
                progress: p.percentage / 100,
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text('Đã học ${p.completed}/${p.total} bài'),
                  subtitle: Text('Còn ${p.total - p.completed} bài'),
                ),
              ),
              if (map == null)
                const Text('Chưa tải được chi tiết từng chương.'),
              if (map != null)
                for (final unit in map.units)
                  ListTile(
                    title: Text(unit.title),
                    trailing: Text(
                      '${unit.lessons.where((l) => l.status == LessonStatus.completed).length}/${unit.lessons.length}',
                    ),
                  ),
              PrimaryButton(
                text: next == null
                    ? 'Xem lộ trình'
                    : 'Tiếp tục • ${next.title}',
                onPressed: () async {
                  if (next == null) {
                    await Navigator.pushNamed(context, AppRoutes.roadmap);
                  } else {
                    await Navigator.pushNamed(
                      context,
                      AppRoutes.lesson,
                      arguments: LessonRouteArgs(lessonId: next.id),
                    );
                  }
                  if (context.mounted) await reload();
                },
              ),
            ],
            TextButton.icon(
              onPressed: reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Tải lại'),
            ),
          ],
        ),
      );
    },
  );
}
