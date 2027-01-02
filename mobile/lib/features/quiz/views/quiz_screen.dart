import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/widgets/primary_button.dart';

import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/empty_view.dart';
import '../../roadmap/views/learning_page.dart';
import '../../roadmap/repositories/learning_repository.dart';
import '../models/question.dart';
import '../viewmodels/quiz_view_model.dart';

class QuizScreen extends StatelessWidget {
  final int lessonId;
  const QuizScreen({super.key, required this.lessonId});
  @override
  Widget build(BuildContext context) => QuestionPage(lessonId: lessonId);
}

class QuestionPage extends StatelessWidget {
  final int? lessonId;
  const QuestionPage({super.key, this.lessonId});
  @override
  Widget build(BuildContext context) => LearningPage<List<Question>>(
    title: lessonId == null ? 'Kiểm tra đầu vào' : 'Trắc nghiệm',
    load: (repo) => repo.questions(lessonId),
    content: (context, questions, reload) {
      if (questions.isEmpty) {
        return EmptyView(
          title: 'Chưa có câu hỏi',
          action: TextButton(onPressed: reload, child: const Text('Tải lại')),
        );
      }
      return ChangeNotifierProvider(
        create: (c) => QuizViewModel(
          LearningRepository(c.read<ApiClient>()),
          questions,
          lessonId,
        ),
        child: Consumer<QuizViewModel>(
          builder: (context, vm, _) {
            final result = vm.result;
            if (result != null) return _Result(result, reload);
            final q = vm.current;
            final selected = vm.answers[q.id];
            final last = vm.index == questions.length - 1;
            return PopScope(
              canPop: !vm.busy,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Câu hỏi ${vm.index + 1}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${vm.index + 1}/${questions.length}',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (vm.index + 1) / questions.length,
                            minHeight: 8,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      children: [
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              q.prompt,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (final (optionIndex, option)
                            in q.options.entries.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Material(
                              color: selected == option.key
                                  ? Theme.of(context)
                                        .colorScheme
                                        .primaryContainer
                                  : Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: vm.busy
                                    ? null
                                    : () => vm.choose(option.key),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 56,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected == option.key
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Theme.of(context)
                                                .colorScheme
                                                .outline,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: selected == option.key
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .surfaceContainerLow,
                                        foregroundColor: selected == option.key
                                            ? Colors.white
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                        child: Text(
                                          String.fromCharCode(65 + optionIndex),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(option.value)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (vm.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${vm.error} Chưa xác nhận kết quả. Kiểm tra trước khi nộp lại.',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Row(
                        children: [
                          if (vm.index > 0) ...[
                            IconButton(
                              tooltip: 'Câu trước',
                              onPressed: vm.busy ? null : () => vm.move(-1),
                              icon: const Icon(Icons.arrow_back),
                              style: IconButton.styleFrom(
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                                fixedSize: const Size(48, 48),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: PrimaryButton(
                              text: last
                                  ? (vm.error == null ? 'Nộp bài' : 'Nộp lại')
                                  : 'Câu tiếp theo',
                              isLoading: vm.busy,
                              onPressed: last
                                  ? (vm.ready ? vm.submit : null)
                                  : (selected == null
                                        ? null
                                        : () => vm.move(1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class _Result extends StatelessWidget {
  final Attempt result;
  final VoidCallback reload;
  const _Result(this.result, this.reload);
  @override
  Widget build(BuildContext context) {
    final level = result.recommendation;
    final passed = result.passed;
    final score = result.score;
    final vm = context.watch<QuizViewModel>();
    final progress = vm.progress;
    if (level != null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'English Roadmap • Kết quả đánh giá',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(
            'Hoàn thành bài kiểm tra',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Điểm số của bạn'),
                  const SizedBox(height: 4),
                  Text(
                    '${result.correct}/${result.total} câu đúng',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Divider(height: 24),
                  Text(
                    'Trình độ đề xuất',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _levelLabel(level),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Gợi ý dựa trên kết quả do máy chủ chấm.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Xác nhận lộ trình',
            onPressed: () => Navigator.pop(context, level),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tự chọn trình độ'),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Kết quả bài học',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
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
                  passed == null
                      ? 'Chưa có trạng thái kết quả'
                      : passed
                      ? 'Đạt yêu cầu'
                      : 'Chưa đạt yêu cầu',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: passed == null
                        ? Theme.of(context).colorScheme.onSurface
                        : passed
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (score != null) '$score%',
                    '${result.correct}/${result.total} câu đúng',
                  ].join(' • '),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (score != null) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: score / 100),
                ],
                if (result.completed != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    result.completed!
                        ? 'Bài học đã hoàn thành'
                        : 'Bài học chưa hoàn thành',
                  ),
                ],
              ],
            ),
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 8),
          Text('Tiến độ ${progress.level} • ${progress.percentage}%'),
        ] else if (vm.error != null) ...[
          const SizedBox(height: 8),
          Text(vm.error!),
        ],
        if (passed == true && result.nextId != null) ...[
          const SizedBox(height: 20),
          Text(
            'Bài học tiếp theo',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_open_outlined),
              title: const Text('Bài học đã được mở'),
              subtitle: const Text('Mở khóa theo kết quả từ máy chủ'),
            ),
          ),
          PrimaryButton(
            text: 'Học bài tiếp theo',
            icon: Icons.arrow_forward,
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.lesson,
              arguments: LessonRouteArgs(lessonId: result.nextId!),
            ),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton(onPressed: reload, child: const Text('Làm lại')),
        PrimaryButton(
          text: 'Quay lại lộ trình',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.roadmap),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Quay lại bài học'),
        ),
      ],
    );
  }
}

String _levelLabel(String level) => switch (level) {
  'A1' => 'A1 Cơ bản',
  'A2' => 'A2 Sơ trung cấp',
  'B1' => 'B1 Trung cấp',
  _ => level,
};
