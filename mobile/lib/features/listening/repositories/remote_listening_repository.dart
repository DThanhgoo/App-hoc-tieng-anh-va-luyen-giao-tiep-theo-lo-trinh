import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/listening_models.dart';
import 'listening_repository.dart';

class RemoteListeningRepository implements ListeningRepository {
  final ApiClient _apiClient;

  RemoteListeningRepository({required this._apiClient});

  @override
  Future<List<ListeningQuestion>> getListeningQuestions(int lessonId) async {
    final response = await _apiClient.get('/lessons/$lessonId/listening');

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Dữ liệu bài luyện nghe không đúng định dạng.',
      );
    }

    final rawItems = response['items'];
    if (rawItems is! List) {
      return const [];
    }

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(ListeningQuestion.fromJson)
        .toList();
  }

  @override
  Future<ListeningResult> submitListeningAttempt(
    int lessonId,
    List<ListeningAnswerSubmission> answers,
  ) async {
    final response = await _apiClient.post(
      '/lessons/$lessonId/listening-attempts',
      data: {'answers': answers.map((a) => a.toJson()).toList()},
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Phản hồi kết quả luyện nghe không hợp lệ.',
      );
    }

    return ListeningResult.fromJson(response);
  }
}
