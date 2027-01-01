import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/scenario_models.dart';
import 'conversation_repository.dart';

class RemoteConversationRepository implements ConversationRepository {
  final ApiClient _apiClient;

  RemoteConversationRepository({required this._apiClient});

  @override
  Future<List<ScenarioSummary>> getScenarios({String? level}) async {
    final normalizedLevel = level?.trim().toUpperCase();
    final response = await _apiClient.get(
      '/scenarios',
      queryParameters: (normalizedLevel != null && normalizedLevel.isNotEmpty)
          ? {'level': normalizedLevel}
          : null,
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Dữ liệu danh sách tình huống không đúng định dạng.',
      );
    }

    final rawItems = response['items'];
    if (rawItems is! List) {
      return const [];
    }

    final scenarios = rawItems
        .whereType<Map<String, dynamic>>()
        .map(ScenarioSummary.fromJson)
        .toList();

    if (normalizedLevel != null && normalizedLevel.isNotEmpty) {
      return scenarios
          .where((item) => item.level.toUpperCase() == normalizedLevel)
          .toList();
    }

    return scenarios;
  }

  @override
  Future<ScenarioDetail> getScenarioDetail(int scenarioId) async {
    final response = await _apiClient.get('/scenarios/$scenarioId');

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Dữ liệu chi tiết kịch bản không đúng định dạng.',
      );
    }

    return ScenarioDetail.fromJson(response);
  }

  @override
  Future<ScenarioCompletionResult> completeScenario(int scenarioId) async {
    final response = await _apiClient.post(
      '/scenarios/$scenarioId/complete',
      data: const <String, dynamic>{},
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Phản hồi hoàn thành kịch bản không hợp lệ.',
      );
    }

    return ScenarioCompletionResult.fromJson(response);
  }
}
