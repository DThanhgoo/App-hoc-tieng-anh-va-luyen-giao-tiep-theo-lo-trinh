import '../../../core/network/api_exception.dart';
import '../models/ai_tutor_models.dart';
import 'ai_tutor_repository.dart';

/// Explicit dev/test mock repository for CV-03 and CV-04 unit/widget testing.
///
/// Must NEVER be used to fake AI responses when the real Backend fails.
class MockAiTutorRepository implements AiTutorRepository {
  final String level;
  final ApiException? createSessionError;
  final ApiException? loadMessagesError;
  ApiException? sendMessageError;
  final List<ChatMessage> _messages = [];
  final Map<String, SendMessageResponse> _processedClientMessageIds = {};
  final List<String> receivedClientMessageIds = [];
  int _nextMessageId = 1;

  MockAiTutorRepository({
    this.level = 'A2',
    this.createSessionError,
    this.loadMessagesError,
    this.sendMessageError,
    List<ChatMessage>? initialMessages,
  }) {
    if (initialMessages != null) {
      _messages.addAll(initialMessages);
      _nextMessageId = initialMessages.length + 1;
    }
  }

  @override
  Future<ConversationSession> createSession({int? scenarioId}) async {
    if (createSessionError != null) {
      throw createSessionError!;
    }
    return ConversationSession(
      id: 100,
      level: level,
      scenarioId: scenarioId,
      createdAt: DateTime.utc(2027, 1, 1, 10, 0),
    );
  }

  @override
  Future<List<ChatMessage>> getMessages(int sessionId) async {
    if (loadMessagesError != null) {
      throw loadMessagesError!;
    }
    return List<ChatMessage>.unmodifiable(_messages);
  }

  @override
  Future<SendMessageResponse> sendMessage({
    required int sessionId,
    required String clientMessageId,
    required String text,
  }) async {
    receivedClientMessageIds.add(clientMessageId);

    if (sendMessageError != null) {
      throw sendMessageError!;
    }

    // Mimic server idempotency by clientMessageId.
    final existing = _processedClientMessageIds[clientMessageId];
    if (existing != null) {
      return existing;
    }

    final now = DateTime.now().toUtc();
    final userMsg = ChatMessage(
      id: _nextMessageId++,
      role: ChatMessageRole.user,
      text: text,
      createdAt: now,
    );
    final assistantMsg = ChatMessage(
      id: _nextMessageId++,
      role: ChatMessageRole.assistant,
      text:
          '[Dev Mock] Thanks for saying: "$text". What would you like to talk about next?',
      createdAt: now.add(const Duration(seconds: 1)),
    );

    _messages.addAll([userMsg, assistantMsg]);
    final response = SendMessageResponse(
      userMessage: userMsg,
      assistantMessage: assistantMsg,
    );
    _processedClientMessageIds[clientMessageId] = response;
    return response;
  }
}
