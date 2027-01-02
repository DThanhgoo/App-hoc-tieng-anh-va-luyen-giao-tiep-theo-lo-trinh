import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_route_observer.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/streak.dart';
import '../viewmodels/streak_viewmodel.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> with RouteAware {
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<StreakViewModel>().load();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    if (_route != null) appRouteObserver.unsubscribe(this);
    _route = route;
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    context.read<StreakViewModel>().refresh();
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StreakViewModel>();
    final streak = viewModel.streak;
    return AppScaffold(
      title: 'Chuỗi ngày học',
      body: switch (viewModel.status) {
        StreakStatus.initial || StreakStatus.loading when streak == null =>
          const LoadingView(message: 'Đang tải chuỗi ngày học...'),
        StreakStatus.error when streak == null => ErrorView(
          message: viewModel.errorMessage ?? 'Không thể tải chuỗi ngày học.',
          onRetry: viewModel.refresh,
        ),
        _ when streak == null => const EmptyView(
          title: 'Chưa có dữ liệu chuỗi ngày học',
        ),
        _ when viewModel.isEmpty => EmptyView(
          title: 'Bắt đầu chuỗi ngày học của bạn',
          message:
              viewModel.errorMessage ??
              'Hãy hoàn thành một buổi học để dữ liệu được cập nhật.',
          icon: Icons.local_fire_department_outlined,
          action: TextButton(
            onPressed: viewModel.refresh,
            child: const Text('Tải lại'),
          ),
        ),
        _ => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (viewModel.status == StreakStatus.error)
                _InlineError(
                  message: viewModel.errorMessage!,
                  onRetry: viewModel.refresh,
                ),
              _StreakSummary(streak: streak),
            ],
          ),
        ),
      },
    );
  }
}

class _StreakSummary extends StatelessWidget {
  final Streak streak;

  const _StreakSummary({required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  '${streak.currentDays}',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('ngày liên tục', style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('Kỷ lục chuỗi học'),
            trailing: Text(
              '${streak.longestDays} ngày',
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Ngày học gần nhất'),
            trailing: Text(
              streak.lastStudyDate == null
                  ? 'Chưa có'
                  : _formatDate(streak.lastStudyDate!),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.error_outline, color: AppColors.error),
        title: Text(message),
        trailing: IconButton(
          tooltip: 'Thử lại',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}
