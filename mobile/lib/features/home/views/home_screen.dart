import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_navigation_bar.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/models/user_profile.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/home_dashboard.dart';
import '../viewmodels/home_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeViewModel>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    final authUser = context.watch<AuthViewModel>().currentUser;
    final dashboard = homeViewModel.dashboard;

    return AppScaffold(
      showAppBar: false,
      bottomNavigationBar: const AppNavigationBar(selectedIndex: 0),
      body: switch (homeViewModel.status) {
        HomeStatus.initial || HomeStatus.loading => const LoadingView(
          message: 'Đang tải trang chủ...',
        ),
        HomeStatus.error => ErrorView(
          message: homeViewModel.errorMessage ?? 'Không thể tải trang chủ.',
          onRetry: homeViewModel.loadDashboard,
        ),
        HomeStatus.loaded when dashboard != null => _HomeContent(
          dashboard: dashboard,
          user: authUser ?? dashboard.user,
        ),
        HomeStatus.loaded => const EmptyView(
          title: 'Chưa có dữ liệu trang chủ',
          message: 'Hãy thử tải lại để cập nhật hồ sơ và tiến độ.',
        ),
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  final HomeDashboard dashboard;
  final UserProfile user;

  const _HomeContent({required this.dashboard, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userName = user.displayName.trim();
    final level = _levelLabel(dashboard.progress.level);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'English Roadmap',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.subtext,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  userName.isEmpty ? 'Xin chào!' : 'Xin chào, $userName',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _LevelBadge(label: level),
            ],
          ),
          const SizedBox(height: 20),
          _ProgressCard(progress: dashboard.progress),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bài học hiện tại',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.roadmap),
                child: const Text('Xem lộ trình'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (dashboard.currentLesson case final lesson?)
            _CurrentLessonCard(lesson: lesson)
          else
            Card(
              child: SizedBox(
                height: 190,
                child: EmptyView(
                  title: 'Chưa có bài học khả dụng',
                  message: 'Lộ trình hiện chưa có bài được mở.',
                  action: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.roadmap),
                    child: const Text('Mở lộ trình'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Luyện tập nhanh', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickPracticeCard(
                  title: 'Hội thoại theo kịch bản',
                  subtitle: level,
                  icon: Icons.menu_book_outlined,
                  tint: AppColors.secondaryContainer,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.conversation),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickPracticeCard(
                  title: 'Hội thoại với AI',
                  subtitle: 'Luyện hội thoại',
                  icon: Icons.smart_toy_outlined,
                  tint: AppColors.primaryContainer,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.aiTutor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Hoạt động học tập', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.local_fire_department_outlined),
                  title: const Text('Chuỗi ngày học'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.streak),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.leaderboard_outlined),
                  title: const Text('Bảng xếp hạng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.leaderboard),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Nhắc học'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final ProgressSummary progress;

  const _ProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = progress.completionPercent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tiến độ lộ trình',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _levelLabel(progress.level),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đã hoàn thành ${progress.completedLessons}/${progress.totalLessons} bài học',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtext,
                    ),
                  ),
                ),
                Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 8,
                backgroundColor: AppColors.mutedSurface,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.progress),
                child: const Text('Xem tiến độ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentLessonCard extends StatelessWidget {
  final CurrentLesson lesson;

  const _CurrentLessonCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Unit ${lesson.unitOrderIndex} · Bài ${lesson.lessonOrderIndex}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Icon(
                  Icons.menu_book_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(lesson.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 18),
            PrimaryButton(
              text: 'Tiếp tục học',
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.lesson,
                arguments: LessonRouteArgs(lessonId: lesson.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPracticeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  const _QuickPracticeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: tint,
                child: Icon(
                  icon,
                  color: tint == AppColors.secondaryContainer
                      ? AppColors.onSecondaryContainer
                      : AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.subtext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final String label;

  const _LevelBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.text),
        ),
      ),
    );
  }
}

String _levelLabel(String level) => switch (level) {
  'A1' => 'A1 Cơ bản',
  'A2' => 'A2 Sơ trung cấp',
  'B1' => 'B1 Trung cấp',
  _ => level,
};
