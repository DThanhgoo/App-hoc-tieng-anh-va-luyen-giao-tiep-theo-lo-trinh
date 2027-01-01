import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../conversation/models/scenario_models.dart';
import '../../conversation/repositories/conversation_repository.dart';
import '../../conversation/widgets/conversation_bubble.dart';
import '../../speech/speech.dart';
import '../models/ai_tutor_models.dart';
import '../repositories/ai_tutor_repository.dart';
import '../repositories/mock_ai_tutor_repository.dart';
import '../repositories/remote_ai_tutor_repository.dart';
import '../viewmodels/ai_tutor_viewmodel.dart';

class AiTutorScreen extends StatefulWidget {
  final int? scenarioId;
  final AiTutorRepository? repository;
  final SpeechService? speechService;
  final bool useMockData;

  const AiTutorScreen({
    super.key,
    this.scenarioId,
    this.repository,
    this.speechService,
    this.useMockData = kUseMockConversationData,
  });

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  late final AiTutorViewModel _viewModel;
  late final SpeechController _speechController;
  final TextEditingController _inputController = TextEditingController();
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
      _viewModel = AiTutorViewModel(
        repository: repo,
        scenarioId: widget.scenarioId,
      );
      _speechController = SpeechController(service: speechService);
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewModel.initializeSession();
        }
      });
    }
  }

  AiTutorRepository _resolveRepository(BuildContext context) {
    if (widget.repository != null) return widget.repository!;
    if (widget.useMockData) return MockAiTutorRepository();
    final apiClient = Provider.of<ApiClient>(context, listen: false);
    return RemoteAiTutorRepository(apiClient: apiClient);
  }

  @override
  void dispose() {
    _inputController.dispose();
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

  Future<void> _handleSend() async {
    await _speechController.stopAll();
    final text = _inputController.text;
    final sent = await _viewModel.sendMessage(text);
    if (sent) {
      _inputController.clear();
      _scrollToBottom();
    } else if (_viewModel.failedMessage != null) {
      _inputController.clear();
      _scrollToBottom();
    }
  }

  Future<void> _handleRetryFailed() async {
    await _speechController.stopAll();
    final sent = await _viewModel.retryFailedMessage();
    if (sent) {
      _scrollToBottom();
    }
  }

  Future<void> _toggleMic() async {
    if (_viewModel.isSending) return;
    if (_speechController.isListening) {
      await _speechController.stopListening();
      return;
    }

    await _speechController.startListening(
      localeId: 'en_US',
      onTranscriptChanged: (transcript) {
        _viewModel.clearValidationError();
        _inputController.value = TextEditingValue(
          text: transcript,
          selection: TextSelection.collapsed(offset: transcript.length),
        );
      },
    );
  }

  void _openScriptedFallback() {
    if (widget.scenarioId != null && widget.scenarioId! > 0) {
      Navigator.pushNamed(
        context,
        AppRoutes.scenario,
        arguments: ScenarioRouteArgs(scenarioId: widget.scenarioId!),
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.conversation);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AiTutorViewModel>.value(value: _viewModel),
        ChangeNotifierProvider<SpeechController>.value(
          value: _speechController,
        ),
      ],
      child: Consumer2<AiTutorViewModel, SpeechController>(
        builder: (context, viewModel, speech, _) {
          final levelLabel = formatLevelLabel(viewModel.session?.level);
          final subtitleParts = <String>[
            if (widget.scenarioId != null) 'Kịch bản #${widget.scenarioId}',
            if (levelLabel.isNotEmpty) levelLabel,
          ];

          return AppScaffold(
            centerTitle: false,
            titleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hội thoại với AI',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (subtitleParts.isNotEmpty)
                  Text(
                    subtitleParts.join(' • '),
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
            body: _buildBody(context, viewModel, speech),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AiTutorViewModel viewModel,
    SpeechController speech,
  ) {
    switch (viewModel.status) {
      case AiTutorStatus.initial:
      case AiTutorStatus.initializing:
        return const LoadingView(
          message: 'Đang khởi tạo phiên hội thoại AI...',
        );
      case AiTutorStatus.initError:
        return SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ErrorView(
                message:
                    viewModel.initErrorMessage ??
                    'Không thể kết nối trợ lý AI lúc này.',
                onRetry: viewModel.initializeSession,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: OutlinedButton.icon(
                  onPressed: _openScriptedFallback,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Chuyển sang luyện theo kịch bản'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      case AiTutorStatus.ready:
        return _buildChatContent(context, viewModel, speech);
    }
  }

  Widget _buildChatContent(
    BuildContext context,
    AiTutorViewModel viewModel,
    SpeechController speech,
  ) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.useMockData) const MockModeBanner(),
              if (viewModel.messages.isEmpty &&
                  !viewModel.isSending &&
                  viewModel.failedMessage == null)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.smart_toy_outlined,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Sẵn sàng luyện giao tiếp tiếng Anh',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hãy nhập hoặc nói một câu tiếng Anh bất kỳ để bắt đầu trò chuyện cùng trợ lý AI. Bạn luôn có thể chỉnh sửa nội dung trước khi gửi.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.subtext,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final message in viewModel.messages)
                ConversationBubble(
                  senderLabel: message.isUser ? 'Bạn' : 'Trợ lý AI',
                  text: message.text,
                  isLearner: message.isUser,
                  isSpeaking: speech.isSpeakingText(message.text),
                  speakLabel: message.isUser ? 'Nghe' : 'Nghe phản hồi',
                  onSpeakToggle: () => speech.speak(message.text),
                ),
              if (viewModel.isSending && viewModel.inFlightText != null) ...[
                ConversationBubble(
                  senderLabel: 'Bạn (đang gửi...)',
                  text: viewModel.inFlightText!,
                  isLearner: true,
                ),
                const _ThinkingIndicatorBubble(),
              ],
              if (viewModel.failedMessage != null) ...[
                const SizedBox(height: 8),
                _FailedMessageCard(
                  failed: viewModel.failedMessage!,
                  isSending: viewModel.isSending,
                  onRetry: _handleRetryFailed,
                  onSwitchToScripted: _openScriptedFallback,
                  onDismiss: viewModel.dismissFailedMessage,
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
            ],
          ),
        ),
        _ChatComposer(
          controller: _inputController,
          viewModel: viewModel,
          speech: speech,
          onToggleMic: _toggleMic,
          onSend: _handleSend,
        ),
      ],
    );
  }
}

class _ThinkingIndicatorBubble extends StatelessWidget {
  const _ThinkingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      label: 'Trợ lý AI đang suy nghĩ phản hồi',
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                'Trợ lý AI đang phản hồi...',
                style: theme.textTheme.bodyMedium?.copyWith(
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

class _FailedMessageCard extends StatelessWidget {
  final PendingFailedMessage failed;
  final bool isSending;
  final VoidCallback onRetry;
  final VoidCallback onSwitchToScripted;
  final VoidCallback onDismiss;

  const _FailedMessageCard({
    required this.failed,
    required this.isSending,
    required this.onRetry,
    required this.onSwitchToScripted,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Gửi tin nhắn thất bại',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.error,
                tooltip: 'Đóng lỗi',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            failed.errorMessage,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF410002),
            ),
          ),
          if (failed.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Nội dung chưa gửi: "${failed.text}"',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: const Color(0xFF410002),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (failed.text.isNotEmpty)
                FilledButton.icon(
                  onPressed: isSending ? null : onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Thử gửi lại'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 40),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: onSwitchToScripted,
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('Luyện theo kịch bản'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size(48, 40),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final AiTutorViewModel viewModel;
  final SpeechController speech;
  final VoidCallback onToggleMic;
  final VoidCallback onSend;

  const _ChatComposer({
    required this.controller,
    required this.viewModel,
    required this.speech,
    required this.onToggleMic,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = viewModel.isSending;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (speech.isListening)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
              child: Semantics(
                liveRegion: true,
                label: 'Đang lắng nghe giọng nói tiếng Anh',
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Đang nghe giọng nói tiếng Anh...',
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
            ),
          if (viewModel.validationError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 4),
              child: Text(
                viewModel.validationError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                button: true,
                label: speech.isListening
                    ? 'Dừng ghi âm micro'
                    : 'Nhập bằng giọng nói tiếng Anh',
                child: IconButton.filledTonal(
                  onPressed: (disabled || speech.isRequestingPermission)
                      ? null
                      : onToggleMic,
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
                  enabled: !disabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onChanged: (_) => viewModel.clearValidationError(),
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Nhập câu tiếng Anh...',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Gửi tin nhắn cho trợ lý AI',
                child: IconButton.filled(
                  onPressed: disabled ? null : onSend,
                  tooltip: 'Gửi tin nhắn',
                  icon: disabled
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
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
