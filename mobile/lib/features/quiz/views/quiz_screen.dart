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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  StudyHeader(
                    q.prompt,
                    'Câu ${vm.index + 1}/${questions.length}   •   Đã chọn ${vm.answers.length}',
                    progress: vm.answers.length / questions.length,
                  ),
                  const SizedBox(height: 16),
                  for (final option in q.options.entries)
                    Card(
                      child: ListTile(
                        selected: selected == option.key,
                        leading: Icon(
                          selected == option.key
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        title: Text(option.value),
                        onTap: vm.busy ? null : () => vm.choose(option.key),
                      ),
                    ),
                  if (vm.error != null)
                    Text(
                      '${vm.error} Chưa xác nhận kết quả. Kiểm tra trước khi nộp lại.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Câu trước',
                        onPressed: vm.index == 0 || vm.busy
                            ? null
                            : () => vm.move(-1),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: PrimaryButton(
                          text: last
                              ? (vm.error == null ? 'Nộp bài' : 'Nộp lại')
                              : 'Câu tiếp theo',
                          isLoading: vm.busy,
                          onPressed: last
                              ? (vm.ready ? vm.submit : null)
                              : (selected == null ? null : () => vm.move(1)),
                        ),
                      ),
                    ],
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
    final passed = result.passed == true;
    final vm = context.watch<QuizViewModel>();
    final progress = vm.progress;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Icon(
          level != null || passed
              ? Icons.emoji_events_outlined
              : Icons.school_outlined,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        StudyHeader(
          level != null
              ? 'Đề xuất trình độ $level'
              : '${passed ? "Đạt" : "Chưa đạt"} • ${result.score}%',
          'Đúng ${result.correct}/${result.total} câu',
        ),
        const SizedBox(height: 20),
        if (level != null) ...[
          PrimaryButton(
            text: 'Chọn $level',
            onPressed: () => Navigator.pop(context, level),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tự chọn trình độ'),
          ),
        ] else ...[
          Text(
            result.completed!
                ? 'Bài học đã hoàn thành'
                : 'Bài học chưa hoàn thành',
          ),
          if (progress != null)
            Text('Tiến độ ${progress.level} • ${progress.percentage}%')
          else if (vm.error != null)
            Text(vm.error!),
          if (passed && result.nextId != null)
            PrimaryButton(
              text: 'Học bài vừa mở',
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.lesson,
                arguments: LessonRouteArgs(lessonId: result.nextId!),
              ),
            ),
          OutlinedButton(onPressed: reload, child: const Text('Làm lại')),
          PrimaryButton(
            text: 'Xem tiến độ',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.progress),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Quay lại bài học'),
          ),
        ],
      ],
    );
  }
}
