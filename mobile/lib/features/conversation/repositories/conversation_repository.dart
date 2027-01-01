import '../models/scenario_models.dart';

/// Explicit compile-time flag to enable dev/demo mock repositories.
///
/// Defaults to `false` so integration builds always hit the real backend API
/// and display honest loading/error states instead of silently mocking.
const bool kUseMockConversationData = bool.fromEnvironment(
  'USE_MOCK_CONVERSATION',
  defaultValue: false,
);

abstract class ConversationRepository {
  Future<List<ScenarioSummary>> getScenarios({String? level});

  Future<ScenarioDetail> getScenarioDetail(int scenarioId);

  Future<ScenarioCompletionResult> completeScenario(int scenarioId);
}
