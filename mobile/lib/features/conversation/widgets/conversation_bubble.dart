import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Shared chat bubble used by Scripted Conversation and AI Tutor screens.
class ConversationBubble extends StatelessWidget {
  final String senderLabel;
  final String text;
  final bool isLearner;
  final bool isSpeaking;
  final VoidCallback? onSpeakToggle;
  final String speakLabel;
  final String stopLabel;

  const ConversationBubble({
    super.key,
    required this.senderLabel,
    required this.text,
    required this.isLearner,
    this.isSpeaking = false,
    this.onSpeakToggle,
    this.speakLabel = 'Nghe',
    this.stopLabel = 'Dừng',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final alignment = isLearner
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    final bubbleColor = isLearner ? AppColors.primary : AppColors.surface;
    final textColor = isLearner ? Colors.white : AppColors.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
            child: Text(
              senderLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isLearner
                    ? AppColors.primary
                    : AppColors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.84,
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isLearner ? 16 : 4),
                  bottomRight: Radius.circular(isLearner ? 4 : 16),
                ),
                border: isLearner
                    ? null
                    : Border.all(color: colors.outline, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: textColor,
                      height: 1.4,
                    ),
                  ),
                  if (onSpeakToggle != null) ...[
                    const SizedBox(height: 10),
                    Divider(
                      height: 1,
                      color: isLearner
                          ? Colors.white.withValues(alpha: 0.25)
                          : colors.outline,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Semantics(
                        button: true,
                        label: isSpeaking
                            ? '$stopLabel đọc câu hội thoại'
                            : '$speakLabel câu hội thoại',
                        child: TextButton.icon(
                          onPressed: onSpeakToggle,
                          icon: Icon(
                            isSpeaking
                                ? Icons.stop_circle_outlined
                                : Icons.volume_up_outlined,
                            size: 18,
                          ),
                          label: Text(isSpeaking ? stopLabel : speakLabel),
                          style: TextButton.styleFrom(
                            backgroundColor: isLearner
                                ? Colors.white.withValues(alpha: 0.16)
                                : AppColors.primaryContainer,
                            foregroundColor: isLearner
                                ? Colors.white
                                : AppColors.primary,
                            minimumSize: const Size(48, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MockModeBanner extends StatelessWidget {
  const MockModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.science_outlined,
            size: 18,
            color: AppColors.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Chế độ dữ liệu mẫu (Dev Mock) — chưa kết nối Backend thật.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
