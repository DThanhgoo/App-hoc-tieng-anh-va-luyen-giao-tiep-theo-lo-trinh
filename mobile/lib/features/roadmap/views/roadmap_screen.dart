import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';
import 'package:roadmap/features/roadmap/models/learning_models.dart';
import 'package:roadmap/features/roadmap/views/learning_page.dart';

import '../../../core/widgets/empty_view.dart';

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key});
  @override
  Widget build(BuildContext context) => LearningPage<Roadmap>(
    title: 'Lộ trình học tập',
    load: (repo) => repo.roadmap(),
    content: (context, map, reload) {
      Future<void> open(String route, [int? id]) async {
        await Navigator.pushNamed(
          context,
          route,
          arguments: id == null ? null : LessonRouteArgs(lessonId: id),
        );
        // Khi quay về, đọc lại trạng thái mở khóa từ máy chủ.
        if (context.mounted) await reload();
      }

      final next = map.next;
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            StudyHeader('Trình độ ${map.level}', 'LỘ TRÌNH CỦA BẠN'),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => open(AppRoutes.onboarding),
                  child: const Text('Đổi trình độ'),
                ),
                TextButton.icon(
                  onPressed: () => open(AppRoutes.progress),
                  icon: const Icon(Icons.insights),
                  label: const Text('Tiến độ'),
                ),
              ],
            ),
            if (next != null)
              PrimaryButton(
                text: 'Tiếp tục • ${next.title}',
                onPressed: () => open(AppRoutes.lesson, next.id),
              ),
            if (map.units.isEmpty) const EmptyView(title: 'Chưa có chương học'),
            for (final (index, unit) in map.units.indexed) ...[
              const SizedBox(height: 20),
              Text(
                'Chương ${index + 1} • ${unit.title}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (unit.lessons.isEmpty) const Text('Chưa có bài học'),
              for (final lesson in unit.lessons)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(switch (lesson.status) {
                        LessonStatus.locked => Icons.lock_outline,
                        LessonStatus.completed => Icons.check,
                        LessonStatus.available => Icons.play_arrow,
                      }),
                    ),
                    enabled: lesson.status != LessonStatus.locked,
                    title: Text(lesson.title),
                    subtitle: Text(switch (lesson.status) {
                      LessonStatus.locked => 'Đã khóa',
                      LessonStatus.completed => 'Hoàn thành • Học lại',
                      LessonStatus.available => 'Đang mở',
                    }),
                    onTap: lesson.status == LessonStatus.locked
                        ? null
                        : () => open(AppRoutes.lesson, lesson.id),
                  ),
                ),
            ],
          ],
        ),
      );
    },
  );
}
