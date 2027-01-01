import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../repositories/learning_repository.dart';
import '../viewmodels/load_view_model.dart';

// Các màn học dùng chung cách tải dữ liệu và thử lại.
class LearningPage<T> extends StatelessWidget {
  final String title;
  final Future<T> Function(LearningRepository) load;
  final Widget Function(BuildContext, T, Future<void> Function()) content;
  const LearningPage({
    super.key,
    required this.title,
    required this.load,
    required this.content,
  });
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) {
      final repo = LearningRepository(c.read<ApiClient>());
      return LoadViewModel<T>(() => load(repo))..reload();
    },
    child: Consumer<LoadViewModel<T>>(
      builder: (context, model, _) => AppScaffold(
        title: title,
        body: model.loading
            ? const LoadingView()
            : model.error != null
            ? SingleChildScrollView(
                child: ErrorView(message: model.error!, onRetry: model.reload),
              )
            : content(context, model.data as T, model.reload),
      ),
    ),
  );
}

class StudyHeader extends StatelessWidget {
  final String title, caption;
  final double? progress;
  const StudyHeader(this.title, this.caption, {super.key, this.progress});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(caption, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.headlineSmall),
            if (progress != null) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                color: theme.colorScheme.secondary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
