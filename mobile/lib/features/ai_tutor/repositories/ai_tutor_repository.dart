import '../models/ai_tutor_models.dart';

abstract class AiTutorRepository {
  Future<ConversationSession> createSession({int? scenarioId});

  Future<List<ChatMessage>> getMessages(int sessionId);

  Future<SendMessageResponse> sendMessage({
    required int sessionId,
    required String clientMessageId,
    required String text,
  });
}
