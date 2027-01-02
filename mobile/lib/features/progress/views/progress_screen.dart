import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/theme/app_theme.dart';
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
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Trình độ hiện tại',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _levelLabel(p.level),
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 64,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${p.percentage}%',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppColors.onSecondaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Bài học đã hoàn thành',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            '${p.completed}/${p.total} bài học',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: p.percentage / 100,
                          minHeight: 8,
                          backgroundColor: AppColors.mutedSurface,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${p.percentage}% hoàn thành',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Tiến độ theo học phần',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (map == null)
                const EmptyView(
                  title: 'Chưa có chi tiết học phần',
                  message: 'Thông tin lộ trình chưa tải được.',
                ),
              if (map != null)
                for (final (index, unit) in map.units.indexed)
                  Builder(
                    builder: (context) {
                      final completed = unit.lessons
                          .where(
                            (lesson) => lesson.status == LessonStatus.completed,
                          )
                          .length;
                      final total = unit.lessons.length;
                      final fraction = total == 0 ? 0.0 : completed / total;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Unit ${index + 1} • ${unit.title}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  Text(
                                    '$completed/$total • ${(fraction * 100).round()}%',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.onSecondaryContainer,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: fraction,
                                  minHeight: 7,
                                  backgroundColor: AppColors.mutedSurface,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              const SizedBox(height: 16),
              PrimaryButton(
                text: next == null
                    ? 'Xem lộ trình'
                    : 'Tiếp tục học • ${next.title}',
                icon: Icons.play_arrow_rounded,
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

String _levelLabel(String level) => switch (level) {
  'A1' => 'A1 Cơ bản',
  'A2' => 'A2 Sơ trung cấp',
  'B1' => 'B1 Trung cấp',
  _ => level,
};
