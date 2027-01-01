import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/ai_tutor_models.dart';
import 'ai_tutor_repository.dart';

/// Real Backend integration for CV-04.
///
/// Calls Spring Boot `/api/v1/conversations` endpoints via shared [ApiClient].
/// Never calls any AI provider directly from Flutter.
class RemoteAiTutorRepository implements AiTutorRepository {
  final ApiClient _apiClient;

  RemoteAiTutorRepository({required this._apiClient});

  @override
  Future<ConversationSession> createSession({int? scenarioId}) async {
    final payload = <String, dynamic>{};
    if (scenarioId != null) {
      payload['scenarioId'] = scenarioId;
    }

    final response = await _apiClient.post('/conversations', data: payload);

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Không thể khởi tạo phiên hội thoại AI.',
      );
    }

    return ConversationSession.fromJson(response);
  }

  @override
  Future<List<ChatMessage>> getMessages(int sessionId) async {
    final response = await _apiClient.get('/conversations/$sessionId/messages');

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Dữ liệu lịch sử hội thoại không đúng định dạng.',
      );
    }

    final rawItems = response['items'];
    if (rawItems is! List) {
      return const [];
    }

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(ChatMessage.fromJson)
        .toList();
  }

  @override
  Future<SendMessageResponse> sendMessage({
    required int sessionId,
    required String clientMessageId,
    required String text,
  }) async {
    final response = await _apiClient.post(
      '/conversations/$sessionId/messages',
      data: {'clientMessageId': clientMessageId, 'text': text},
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Phản hồi từ trợ lý AI không hợp lệ.',
      );
    }

    try {
      return SendMessageResponse.fromJson(response);
    } on FormatException {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Phản hồi từ trợ lý AI thiếu dữ liệu cần thiết.',
      );
    }
  }
}
