import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/theme/app_theme.dart';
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
      final lessons = map.units.expand((unit) => unit.lessons).toList();
      final completedCount = lessons
          .where((lesson) => lesson.status == LessonStatus.completed)
          .length;
      final completion = lessons.isEmpty
          ? 0.0
          : completedCount / lessons.length;
      return RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Lộ trình học tập',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                _LevelBadge(level: map.level),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tiến độ ${map.level}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$completedCount/${lessons.length} bài hoàn thành',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${(completion * 100).round()}%',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: completion,
                        minHeight: 8,
                        backgroundColor: AppColors.mutedSurface,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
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
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PrimaryButton(
                  text: 'Bắt đầu bài học',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => open(AppRoutes.lesson, next.id),
                ),
              ),
            if (map.units.isEmpty) const EmptyView(title: 'Chưa có chương học'),
            for (final (index, unit) in map.units.indexed) ...[
              const SizedBox(height: 20),
              Text(
                'Unit ${index + 1} • ${unit.title}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (unit.lessons.isEmpty) const Text('Chưa có bài học'),
              for (final (lessonIndex, lesson) in unit.lessons.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Card(
                    margin: EdgeInsets.zero,
                    color: lesson.status == LessonStatus.locked
                        ? AppColors.mutedSurface
                        : AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: lesson.status == LessonStatus.available
                            ? AppColors.primary
                            : AppColors.outline,
                        width: lesson.status == LessonStatus.available
                            ? 1.5
                            : 0.8,
                      ),
                    ),
                    child: InkWell(
                      onTap: lesson.status == LessonStatus.locked
                          ? null
                          : () => open(AppRoutes.lesson, lesson.id),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: switch (lesson.status) {
                                LessonStatus.locked => AppColors.mutedSurface,
                                LessonStatus.completed =>
                                  AppColors.secondaryContainer,
                                LessonStatus.available => AppColors.primary,
                              },
                              foregroundColor: switch (lesson.status) {
                                LessonStatus.locked => AppColors.subtext,
                                LessonStatus.completed =>
                                  AppColors.onSecondaryContainer,
                                LessonStatus.available => Colors.white,
                              },
                              child: Icon(switch (lesson.status) {
                                LessonStatus.locked => Icons.lock_outline,
                                LessonStatus.completed => Icons.check,
                                LessonStatus.available =>
                                  Icons.play_arrow_rounded,
                              }),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bài ${lessonIndex + 1}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lesson.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color:
                                              lesson.status ==
                                                  LessonStatus.locked
                                              ? AppColors.subtext
                                              : AppColors.text,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusBadge(status: lesson.status),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
    },
  );
}

class _LevelBadge extends StatelessWidget {
  final String level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(level, style: Theme.of(context).textTheme.labelMedium),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final LessonStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      LessonStatus.locked => (
        'Đã khóa',
        AppColors.mutedSurface,
        AppColors.subtext,
      ),
      LessonStatus.completed => (
        'Hoàn thành',
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
      ),
      LessonStatus.available => (
        'Đang mở',
        AppColors.primaryContainer,
        AppColors.text,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
