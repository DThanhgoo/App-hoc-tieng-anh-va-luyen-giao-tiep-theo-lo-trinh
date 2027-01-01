enum ChatMessageRole { user, assistant }

class ConversationSession {
  final int id;
  final String level;
  final int? scenarioId;
  final DateTime? createdAt;

  const ConversationSession({
    required this.id,
    required this.level,
    this.scenarioId,
    this.createdAt,
  });

  factory ConversationSession.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'] as String?;
    return ConversationSession(
      id: (json['id'] as num?)?.toInt() ?? 0,
      level: (json['level'] as String? ?? '').trim().toUpperCase(),
      scenarioId: (json['scenarioId'] as num?)?.toInt(),
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}

class ChatMessage {
  final int id;
  final ChatMessageRole role;
  final String text;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.createdAt,
  });

  bool get isUser => role == ChatMessageRole.user;
  bool get isAssistant => role == ChatMessageRole.assistant;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] as String? ?? '').trim().toUpperCase();
    final rawCreatedAt = json['createdAt'] as String?;
    return ChatMessage(
      id: (json['id'] as num?)?.toInt() ?? 0,
      role: rawRole == 'USER'
          ? ChatMessageRole.user
          : ChatMessageRole.assistant,
      text: (json['text'] as String? ?? '').trim(),
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}

class SendMessageResponse {
  final ChatMessage userMessage;
  final ChatMessage assistantMessage;

  const SendMessageResponse({
    required this.userMessage,
    required this.assistantMessage,
  });

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) {
    final rawUser = json['userMessage'];
    final rawAssistant = json['assistantMessage'];

    if (rawUser is! Map<String, dynamic> ||
        rawAssistant is! Map<String, dynamic>) {
      throw const FormatException(
        'Missing userMessage or assistantMessage in send message response.',
      );
    }

    return SendMessageResponse(
      userMessage: ChatMessage.fromJson(rawUser),
      assistantMessage: ChatMessage.fromJson(rawAssistant),
    );
  }
}

class PendingFailedMessage {
  final String clientMessageId;
  final String text;
  final String errorMessage;
  final int? statusCode;

  const PendingFailedMessage({
    required this.clientMessageId,
    required this.text,
    required this.errorMessage,
    this.statusCode,
  });
}
