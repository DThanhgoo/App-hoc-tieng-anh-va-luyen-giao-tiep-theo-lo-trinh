import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../conversation/repositories/conversation_repository.dart';
import '../../conversation/widgets/conversation_bubble.dart';
import '../../speech/speech.dart';
import '../models/listening_models.dart';
import '../repositories/listening_repository.dart';
import '../repositories/mock_listening_repository.dart';
import '../repositories/remote_listening_repository.dart';
import '../viewmodels/listening_viewmodel.dart';

class ListeningScreen extends StatefulWidget {
  final int lessonId;
  final ListeningRepository? repository;
  final SpeechService? speechService;
  final bool useMockData;

  const ListeningScreen({
    super.key,
    required this.lessonId,
    this.repository,
    this.speechService,
    this.useMockData = kUseMockConversationData,
  });

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  late final ListeningViewModel _viewModel;
  late final SpeechController _speechController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final repo = _resolveRepository(context);
      final speechService = resolveSpeechService(
        context,
        override: widget.speechService,
        useMockData: widget.useMockData,
      );
      _viewModel = ListeningViewModel(
        repository: repo,
        lessonId: widget.lessonId,
      );
      _speechController = SpeechController(service: speechService);
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewModel.loadQuestions();
        }
      });
    }
  }

  ListeningRepository _resolveRepository(BuildContext context) {
    if (widget.repository != null) return widget.repository!;
    if (widget.useMockData) return MockListeningRepository();
    final apiClient = Provider.of<ApiClient>(context, listen: false);
    return RemoteListeningRepository(apiClient: apiClient);
  }

  @override
  void dispose() {
    _speechController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _replay(String spokenText) async {
    await _speechController.stopSpeaking();
    await _speechController.speak(spokenText, localeId: 'en-US');
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ListeningViewModel>.value(value: _viewModel),
        ChangeNotifierProvider<SpeechController>.value(
          value: _speechController,
        ),
      ],
      child: Consumer2<ListeningViewModel, SpeechController>(
        builder: (context, viewModel, speech, _) {
          final showCounter =
              viewModel.status == ListeningStatus.ready ||
              viewModel.status == ListeningStatus.submitting;

          return AppScaffold(
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Luyện nghe',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Bài ${widget.lessonId}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              if (showCounter)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${viewModel.currentIndex + 1}/${viewModel.totalQuestions}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                ),
            ],
            body: _buildBody(context, viewModel, speech),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ListeningViewModel viewModel,
    SpeechController speech,
  ) {
    switch (viewModel.status) {
      case ListeningStatus.initial:
      case ListeningStatus.loading:
        return const LoadingView(message: 'Đang tải câu hỏi luyện nghe...');
      case ListeningStatus.error:
        return ErrorView(
          message: viewModel.errorMessage ?? 'Không thể tải bài luyện nghe.',
          onRetry: viewModel.loadQuestions,
        );
      case ListeningStatus.empty:
        return EmptyView(
          icon: Icons.headphones_outlined,
          title: 'Bài học chưa có câu hỏi luyện nghe',
          message: 'Hãy quay lại bài học để tiếp tục phần từ vựng hoặc quiz.',
          action: PrimaryButton(
            text: 'Quay lại',
            width: 180,
            onPressed: () => Navigator.pop(context),
          ),
        );
      case ListeningStatus.submitted:
        return _ListeningResultView(
          result: viewModel.result!,
          questions: viewModel.questions,
          speech: speech,
          useMockData: widget.useMockData,
          onRetry: () {
            speech.stopSpeaking();
            viewModel.retryAttempt();
          },
          onBack: () => Navigator.pop(context),
        );
      case ListeningStatus.ready:
      case ListeningStatus.submitting:
        return _buildQuestionView(context, viewModel, speech);
    }
  }

  Widget _buildQuestionView(
    BuildContext context,
    ListeningViewModel viewModel,
    SpeechController speech,
  ) {
    final theme = Theme.of(context);
    final question = viewModel.currentQuestion!;
    final selectedId = viewModel.selectedOptionFor(question.id);
    final isPlayingCurrent = speech.isSpeakingText(question.spokenText);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: viewModel.progressValue,
              minHeight: 7,
              backgroundColor: AppColors.mutedSurface,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.useMockData) const MockModeBanner(),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Đoạn hội thoại tiếng Anh',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Semantics(
                            button: true,
                            label: isPlayingCurrent
                                ? 'Dừng phát câu tiếng Anh'
                                : 'Phát câu tiếng Anh',
                            child: InkWell(
                              onTap: () => speech.speak(
                                question.spokenText,
                                localeId: 'en-US',
                              ),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isPlayingCurrent
                                      ? Icons.stop_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPlayingCurrent
                                      ? 'Đang phát câu tiếng Anh...'
                                      : 'Nhấn để nghe câu nói',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: isPlayingCurrent ? null : 0,
                                    minHeight: 5,
                                    backgroundColor: AppColors.mutedSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () => _replay(question.spokenText),
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('Nghe lại'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (speech.hasError) ...[
                const SizedBox(height: 12),
                SpeechErrorBanner(
                  error: speech.error!,
                  onRetry: () => _replay(question.spokenText),
                  onDismiss: speech.clearError,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Nghe và chọn đáp án đúng cho câu hỏi sau:',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Text(
                question.prompt,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < question.options.length; i++) ...[
                _OptionTile(
                  letter: String.fromCharCode(65 + i),
                  text: question.options[i].text,
                  isSelected: selectedId == question.options[i].id,
                  enabled: !viewModel.isSubmitting,
                  onTap: () => viewModel.selectOption(
                    question.id,
                    question.options[i].id,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (viewModel.submitErrorMessage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          viewModel.submitErrorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (viewModel.totalQuestions > 1) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: viewModel.canGoPrevious
                            ? () {
                                speech.stopSpeaking();
                                viewModel.previousQuestion();
                              }
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: const Text('Câu trước'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: viewModel.canGoNext
                            ? () {
                                speech.stopSpeaking();
                                viewModel.nextQuestion();
                              }
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                        label: const Text('Câu tiếp'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              PrimaryButton(
                text: viewModel.allQuestionsAnswered
                    ? 'Nộp đáp án'
                    : 'Đã chọn ${viewModel.answeredCount}/${viewModel.totalQuestions} câu',
                isLoading: viewModel.isSubmitting,
                onPressed: viewModel.allQuestionsAnswered
                    ? () {
                        speech.stopSpeaking();
                        viewModel.submitAnswers();
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  const _OptionTile({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label: 'Đáp án $letter: $text',
      child: Material(
        color: isSelected ? AppColors.primaryContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.outline,
                width: isSelected ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isSelected
                      ? AppColors.primary
                      : AppColors.mutedSurface,
                  child: Text(
                    letter,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isSelected ? Colors.white : AppColors.text,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ListeningResultView extends StatelessWidget {
  final ListeningResult result;
  final List<ListeningQuestion> questions;
  final SpeechController speech;
  final bool useMockData;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const _ListeningResultView({
    required this.result,
    required this.questions,
    required this.speech,
    required this.useMockData,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passed = result.scorePercent >= 70;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (useMockData) const MockModeBanner(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  passed
                      ? Icons.check_circle_outline_rounded
                      : Icons.insights_rounded,
                  size: 56,
                  color: passed ? AppColors.success : AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text('Kết quả luyện nghe', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  '${result.scorePercent}%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: passed ? AppColors.success : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _StatChip(
                      icon: Icons.check_circle_outline,
                      label:
                          'Đúng: ${result.correctCount}/${result.totalQuestions}',
                      background: AppColors.secondaryContainer,
                      foreground: AppColors.onSecondaryContainer,
                    ),
                    _StatChip(
                      icon: Icons.cancel_outlined,
                      label: 'Chưa đúng: ${result.incorrectCount}',
                      background: AppColors.mutedSurface,
                      foreground: AppColors.subtext,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Điểm số được chấm trực tiếp từ máy chủ.',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Xem lại nội dung câu nghe',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < questions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Câu ${i + 1}: ${questions[i].prompt}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        IconButton(
                          onPressed: () => speech.speak(
                            questions[i].spokenText,
                            localeId: 'en-US',
                          ),
                          tooltip:
                              speech.isSpeakingText(questions[i].spokenText)
                              ? 'Dừng phát'
                              : 'Nghe lại câu này',
                          icon: Icon(
                            speech.isSpeakingText(questions[i].spokenText)
                                ? Icons.stop_circle_outlined
                                : Icons.volume_up_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${questions[i].spokenText}"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.subtext,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        PrimaryButton(
          text: 'Làm lại bài nghe',
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onBack,
          child: const Text('Quay lại bài học'),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
