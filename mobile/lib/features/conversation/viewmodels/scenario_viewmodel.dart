import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/scenario_models.dart';
import '../repositories/conversation_repository.dart';

enum ScenarioLoadStatus { initial, loading, ready, empty, error }

class ScenarioTurnEntry {
  final int stepId;
  final String partnerText;
  final String? learnerResponse;

  const ScenarioTurnEntry({
    required this.stepId,
    required this.partnerText,
    this.learnerResponse,
  });

  ScenarioTurnEntry copyWith({String? learnerResponse}) {
    return ScenarioTurnEntry(
      stepId: stepId,
      partnerText: partnerText,
      learnerResponse: learnerResponse ?? this.learnerResponse,
    );
  }
}

class ScenarioViewModel extends ChangeNotifier {
  final ConversationRepository _repository;
  final int scenarioId;

  ScenarioLoadStatus _status = ScenarioLoadStatus.initial;
  ScenarioDetail? _scenario;
  int _currentStepIndex = 0;
  bool _showHints = false;
  bool _isCompleting = false;
  bool _isCompleted = false;
  String? _errorMessage;
  String? _completeErrorMessage;
  final Map<int, String> _learnerResponsesByStepId = {};
  bool _isDisposed = false;

  ScenarioViewModel({required this._repository, required this.scenarioId});

  ScenarioLoadStatus get status => _status;
  ScenarioDetail? get scenario => _scenario;
  int get currentStepIndex => _currentStepIndex;
  bool get showHints => _showHints;
  bool get isCompleting => _isCompleting;
  bool get isCompleted => _isCompleted;
  String? get errorMessage => _errorMessage;
  String? get completeErrorMessage => _completeErrorMessage;

  List<ScenarioStep> get steps => _scenario?.steps ?? const [];
  int get totalSteps => steps.length;

  ScenarioStep? get currentStep =>
      (steps.isNotEmpty && _currentStepIndex < steps.length)
      ? steps[_currentStepIndex]
      : null;

  bool get isLastStep =>
      steps.isNotEmpty && _currentStepIndex == steps.length - 1;

  bool get canComplete =>
      _status == ScenarioLoadStatus.ready &&
      isLastStep &&
      !_isCompleting &&
      !_isCompleted;

  double get progressValue {
    if (steps.isEmpty) return 0;
    if (_isCompleted) return 1.0;
    return (_currentStepIndex + 1) / steps.length;
  }

  List<ScenarioTurnEntry> get visibleTurns {
    if (steps.isEmpty) return const [];
    final end = (_currentStepIndex + 1).clamp(0, steps.length);
    return List.generate(end, (index) {
      final step = steps[index];
      return ScenarioTurnEntry(
        stepId: step.id,
        partnerText: step.partnerText,
        learnerResponse: _learnerResponsesByStepId[step.id],
      );
    });
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadScenario() async {
    _status = ScenarioLoadStatus.loading;
    _errorMessage = null;
    _completeErrorMessage = null;
    _safeNotify();

    try {
      final detail = await _repository.getScenarioDetail(scenarioId);
      _scenario = detail;
      _currentStepIndex = 0;
      _showHints = false;
      _isCompleted = false;
      _learnerResponsesByStepId.clear();

      _status = detail.steps.isEmpty
          ? ScenarioLoadStatus.empty
          : ScenarioLoadStatus.ready;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ScenarioLoadStatus.error;
    } catch (_) {
      _errorMessage = 'Không thể tải kịch bản giao tiếp. Vui lòng thử lại.';
      _status = ScenarioLoadStatus.error;
    } finally {
      _safeNotify();
    }
  }

  void toggleHints() {
    _showHints = !_showHints;
    _safeNotify();
  }

  void saveCurrentLearnerResponse(String text) {
    final step = currentStep;
    if (step == null) return;
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) {
      _learnerResponsesByStepId[step.id] = trimmed;
      _safeNotify();
    }
  }

  bool nextStep({String? learnerResponse}) {
    final step = currentStep;
    if (step == null || isLastStep) return false;

    final cleaned = learnerResponse?.trim();
    if (cleaned != null && cleaned.isNotEmpty) {
      _learnerResponsesByStepId[step.id] = cleaned;
    } else if (!_learnerResponsesByStepId.containsKey(step.id) &&
        step.expectedResponses.isNotEmpty) {
      // Record the first suggested line only if learner advanced without typing.
      _learnerResponsesByStepId[step.id] = step.expectedResponses.first;
    }

    _currentStepIndex++;
    _showHints = false;
    _completeErrorMessage = null;
    _safeNotify();
    return true;
  }

  Future<bool> completeScenario({String? finalLearnerResponse}) async {
    if (!isLastStep || _isCompleting) return false;

    final step = currentStep;
    final cleaned = finalLearnerResponse?.trim();
    if (step != null && cleaned != null && cleaned.isNotEmpty) {
      _learnerResponsesByStepId[step.id] = cleaned;
    }

    _isCompleting = true;
    _completeErrorMessage = null;
    _safeNotify();

    try {
      final result = await _repository.completeScenario(scenarioId);
      if (result.completed) {
        _isCompleted = true;
        return true;
      }
      _completeErrorMessage = 'Máy chủ chưa xác nhận hoàn thành kịch bản.';
      return false;
    } on ApiException catch (e) {
      _completeErrorMessage = e.message;
      return false;
    } catch (_) {
      _completeErrorMessage =
          'Không thể lưu trạng thái hoàn thành. Vui lòng thử lại.';
      return false;
    } finally {
      _isCompleting = false;
      _safeNotify();
    }
  }

  void restart() {
    if (_scenario == null || _scenario!.steps.isEmpty) return;
    _currentStepIndex = 0;
    _showHints = false;
    _isCompleted = false;
    _completeErrorMessage = null;
    _learnerResponsesByStepId.clear();
    _safeNotify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
