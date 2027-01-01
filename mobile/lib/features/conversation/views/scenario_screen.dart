import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../speech/speech.dart';
import '../models/scenario_models.dart';
import '../repositories/conversation_repository.dart';
import '../repositories/mock_conversation_repository.dart';
import '../repositories/remote_conversation_repository.dart';
import '../viewmodels/scenario_viewmodel.dart';
import '../widgets/conversation_bubble.dart';

class ScenarioScreen extends StatefulWidget {
  final int scenarioId;
  final ConversationRepository? repository;
  final SpeechService? speechService;
  final bool useMockData;

  const ScenarioScreen({
    super.key,
    required this.scenarioId,
    this.repository,
    this.speechService,
    this.useMockData = kUseMockConversationData,
  });

  @override
  State<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends State<ScenarioScreen> {
  late final ScenarioViewModel _viewModel;
  late final SpeechController _speechController;
  final TextEditingController _responseController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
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
      _viewModel = ScenarioViewModel(
        repository: repo,
        scenarioId: widget.scenarioId,
      );
      _speechController = SpeechController(service: speechService);
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewModel.loadScenario();
        }
      });
    }
  }

  ConversationRepository _resolveRepository(BuildContext context) {
    if (widget.repository != null) return widget.repository!;
    if (widget.useMockData) return MockConversationRepository();
    final apiClient = Provider.of<ApiClient>(context, listen: false);
    return RemoteConversationRepository(apiClient: apiClient);
  }

  @override
  void dispose() {
    _responseController.dispose();
    _scrollController.dispose();
    _speechController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleNextStep() async {
    await _speechController.stopAll();
    final advanced = _viewModel.nextStep(
      learnerResponse: _responseController.text,
    );
    if (advanced) {
      _responseController.clear();
      _scrollToBottom();
    }
  }

  Future<void> _handleComplete() async {
    await _speechController.stopAll();
    final ok = await _viewModel.completeScenario(
      finalLearnerResponse: _responseController.text,
    );
    if (ok) {
      _responseController.clear();
      _scrollToBottom();
    }
  }

  Future<void> _toggleMic() async {
    if (_speechController.isListening) {
      await _speechController.stopListening();
      return;
    }
    await _speechController.startListening(
      localeId: 'en_US',
      onTranscriptChanged: (transcript) {
        _responseController.value = TextEditingValue(
          text: transcript,
          selection: TextSelection.collapsed(offset: transcript.length),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ScenarioViewModel>.value(value: _viewModel),
        ChangeNotifierProvider<SpeechController>.value(
          value: _speechController,
        ),
      ],
      child: Consumer2<ScenarioViewModel, SpeechController>(
        builder: (context, viewModel, speech, _) {
          final scenario = viewModel.scenario;
          final levelBadge = formatLevelLabel(scenario?.level);

          return AppScaffold(
            titleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hội thoại theo kịch bản',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  scenario?.title ?? 'Kịch bản #${widget.scenarioId}',
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            centerTitle: false,
            actions: [
              if (levelBadge.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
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
                        levelBadge,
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
    ScenarioViewModel viewModel,
    SpeechController speech,
  ) {
    switch (viewModel.status) {
      case ScenarioLoadStatus.initial:
      case ScenarioLoadStatus.loading:
        return const LoadingView(message: 'Đang tải kịch bản giao tiếp...');
      case ScenarioLoadStatus.error:
        return ErrorView(
          message: viewModel.errorMessage ?? 'Không thể tải kịch bản.',
          onRetry: viewModel.loadScenario,
        );
      case ScenarioLoadStatus.empty:
        return EmptyView(
          icon: Icons.speaker_notes_off_outlined,
          title: 'Kịch bản chưa có lượt thoại',
          message: 'Vui lòng chọn tình huống khác để luyện tập.',
          action: PrimaryButton(
            text: 'Quay lại',
            width: 180,
            onPressed: () => Navigator.pop(context),
          ),
        );
      case ScenarioLoadStatus.ready:
        return _buildReadyContent(context, viewModel, speech);
    }
  }

  Widget _buildReadyContent(
    BuildContext context,
    ScenarioViewModel viewModel,
    SpeechController speech,
  ) {
    final theme = Theme.of(context);
    final currentStep = viewModel.currentStep;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.useMockData) const MockModeBanner(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tiến độ hội thoại',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.subtext,
                    ),
                  ),
                  Text(
                    '${viewModel.currentStepIndex + 1}/${viewModel.totalSteps} lượt',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: viewModel.progressValue,
                  minHeight: 8,
                  backgroundColor: AppColors.mutedSurface,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              for (final turn in viewModel.visibleTurns) ...[
                ConversationBubble(
                  senderLabel: 'Đối tác hội thoại',
                  text: turn.partnerText,
                  isLearner: false,
                  isSpeaking: speech.isSpeakingText(turn.partnerText),
                  onSpeakToggle: () => speech.speak(turn.partnerText),
                ),
                if (turn.learnerResponse != null &&
                    turn.learnerResponse!.isNotEmpty)
                  ConversationBubble(
                    senderLabel: 'Bạn • Học viên',
                    text: turn.learnerResponse!,
                    isLearner: true,
                    isSpeaking: speech.isSpeakingText(turn.learnerResponse!),
                    onSpeakToggle: () => speech.speak(turn.learnerResponse!),
                  ),
              ],
              if (speech.hasError) ...[
                const SizedBox(height: 8),
                SpeechErrorBanner(
                  error: speech.error!,
                  onRetry: speech.error!.type == SpeechErrorType.ttsFailed
                      ? null
                      : _toggleMic,
                  onOpenSettings: speech.openAppSettings,
                  onDismiss: speech.clearError,
                ),
              ],
              if (viewModel.isCompleted) ...[
                const SizedBox(height: 12),
                _CompletionCard(
                  onRestart: () {
                    _responseController.clear();
                    viewModel.restart();
                  },
                  onPracticeWithAi: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.aiTutor,
                      arguments: AiTutorRouteArgs(
                        scenarioId: widget.scenarioId,
                      ),
                    );
                  },
                  onBack: () => Navigator.pop(context),
                ),
              ] else if (currentStep != null) ...[
                const SizedBox(height: 8),
                _HintPanel(
                  step: currentStep,
                  showHints: viewModel.showHints,
                  speech: speech,
                  onToggle: viewModel.toggleHints,
                  onSelectSuggestedResponse: (text) {
                    _responseController.value = TextEditingValue(
                      text: text,
                      selection: TextSelection.collapsed(offset: text.length),
                    );
                    viewModel.saveCurrentLearnerResponse(text);
                  },
                ),
              ],
              if (viewModel.completeErrorMessage != null) ...[
                const SizedBox(height: 12),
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
                          viewModel.completeErrorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: viewModel.isCompleting
                            ? null
                            : _handleComplete,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!viewModel.isCompleted)
          _BottomActionBar(
            controller: _responseController,
            viewModel: viewModel,
            speech: speech,
            onToggleMic: _toggleMic,
            onNextStep: _handleNextStep,
            onComplete: _handleComplete,
          ),
      ],
    );
  }
}

class _HintPanel extends StatelessWidget {
  final ScenarioStep step;
  final bool showHints;
  final SpeechController speech;
  final VoidCallback onToggle;
  final ValueChanged<String> onSelectSuggestedResponse;

  const _HintPanel({
    required this.step,
    required this.showHints,
    required this.speech,
    required this.onToggle,
    required this.onSelectSuggestedResponse,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasHints = step.hints.isNotEmpty || step.expectedResponses.isNotEmpty;

    if (!hasHints) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.onSecondaryContainer,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Gợi ý trả lời',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.onSecondaryContainer,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onToggle,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 36)),
                  child: Text(showHints ? 'Ẩn gợi ý' : 'Xem gợi ý'),
                ),
              ],
            ),
            if (showHints) ...[
              if (step.hints.isNotEmpty) ...[
                const SizedBox(height: 6),
                for (final hint in step.hints)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• $hint',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.subtext,
                      ),
                    ),
                  ),
              ],
              if (step.expectedResponses.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Câu trả lời gợi ý (chạm để điền thử):',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.subtext,
                  ),
                ),
                const SizedBox(height: 8),
                for (final sample in step.expectedResponses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => onSelectSuggestedResponse(sample),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mutedSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '"$sample"',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => speech.speak(sample),
                              tooltip: speech.isSpeakingText(sample)
                                  ? 'Dừng đọc mẫu'
                                  : 'Nghe câu mẫu',
                              icon: Icon(
                                speech.isSpeakingText(sample)
                                    ? Icons.stop_circle_outlined
                                    : Icons.volume_up_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final TextEditingController controller;
  final ScenarioViewModel viewModel;
  final SpeechController speech;
  final VoidCallback onToggleMic;
  final VoidCallback onNextStep;
  final VoidCallback onComplete;

  const _BottomActionBar({
    required this.controller,
    required this.viewModel,
    required this.speech,
    required this.onToggleMic,
    required this.onNextStep,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (speech.isListening)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.graphic_eq,
                    color: AppColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đang nghe câu tiếng Anh của bạn...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: speech.stopListening,
                    child: const Text('Dừng ghi âm'),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Semantics(
                button: true,
                label: speech.isListening
                    ? 'Dừng ghi âm'
                    : 'Nói câu trả lời tiếng Anh',
                child: IconButton.filledTonal(
                  onPressed: speech.isRequestingPermission ? null : onToggleMic,
                  tooltip: speech.isListening
                      ? 'Dừng ghi âm'
                      : 'Nói bằng micro',
                  icon: Icon(
                    speech.isListening
                        ? Icons.stop_rounded
                        : Icons.mic_none_rounded,
                  ),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: speech.isListening
                        ? AppColors.errorContainer
                        : AppColors.primaryContainer,
                    foregroundColor: speech.isListening
                        ? AppColors.error
                        : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Nhập hoặc nói câu trả lời của bạn...',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Bước tiếp theo',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: viewModel.isLastStep ? null : onNextStep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.tonalIcon(
                    onPressed: viewModel.canComplete ? onComplete : null,
                    icon: viewModel.isCompleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: const Text('Hoàn thành'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletionCard extends StatelessWidget {
  final VoidCallback onRestart;
  final VoidCallback onPracticeWithAi;
  final VoidCallback onBack;

  const _CompletionCard({
    required this.onRestart,
    required this.onPracticeWithAi,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: AppColors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Đã hoàn thành kịch bản!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.onSecondaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Bạn đã đi qua toàn bộ các lượt hội thoại. Bạn có thể luyện lại kịch bản hoặc mở rộng với trợ lý AI.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              text: 'Luyện tiếp với AI Tutor',
              icon: Icons.smart_toy_outlined,
              onPressed: onPracticeWithAi,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRestart,
                    child: const Text('Luyện lại'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onBack,
                    child: const Text('Danh sách'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
