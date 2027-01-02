import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/leaderboard_entry.dart';
import '../viewmodels/leaderboard_viewmodel.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LeaderboardViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LeaderboardViewModel>();
    final entries = viewModel.entries.toList()
      ..sort((first, second) => first.rank.compareTo(second.rank));
    final body = switch (viewModel.status) {
      LeaderboardStatus.initial || LeaderboardStatus.loading
          when entries.isEmpty =>
        const LoadingView(message: 'Đang tải bảng xếp hạng...'),
      LeaderboardStatus.error when entries.isEmpty => ErrorView(
        message: viewModel.errorMessage ?? 'Không thể tải bảng xếp hạng.',
        onRetry: viewModel.refresh,
      ),
      _ when entries.isEmpty => const EmptyView(
        title: 'Bảng xếp hạng chưa có dữ liệu',
        message: 'Hãy quay lại sau khi có kết quả học tập được ghi nhận.',
        icon: Icons.leaderboard_outlined,
      ),
      _ => RefreshIndicator(
        onRefresh: viewModel.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (viewModel.status == LeaderboardStatus.error)
              _InlineError(
                message: viewModel.errorMessage!,
                onRetry: viewModel.refresh,
              ),
            Text(
              'Xếp hạng người học',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _LeaderboardCard(
                  entry: entry,
                  highlight: entry.rank <= 3,
                ),
              ),
          ],
        ),
      ),
    };

    return AppScaffold(
      title: 'Bảng xếp hạng',
      actions: [
        IconButton(
          tooltip: 'Làm mới',
          onPressed: viewModel.status == LeaderboardStatus.loading
              ? null
              : viewModel.refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: body,
    );
  }
}

class _LeaderboardCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool highlight;

  const _LeaderboardCard({required this.entry, required this.highlight});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: highlight ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: highlight ? theme.colorScheme.primary : null,
              foregroundColor: highlight
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
              child: Text('${entry.rank}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                entry.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: 8),
            Text('${entry.points} điểm', style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.red),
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
