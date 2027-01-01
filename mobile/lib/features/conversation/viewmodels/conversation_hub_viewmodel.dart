import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/scenario_models.dart';
import '../repositories/conversation_repository.dart';

enum ConversationHubStatus { initial, loading, success, empty, error }

class ConversationHubViewModel extends ChangeNotifier {
  final ConversationRepository _repository;

  ConversationHubStatus _status = ConversationHubStatus.initial;
  List<ScenarioSummary> _scenarios = const [];
  String? _activeLevel;
  String? _errorMessage;
  bool _isDisposed = false;

  ConversationHubViewModel({required this._repository});

  ConversationHubStatus get status => _status;
  List<ScenarioSummary> get scenarios => _scenarios;
  String? get activeLevel => _activeLevel;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ConversationHubStatus.loading;

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadScenarios({String? level}) async {
    _activeLevel = level?.trim().isNotEmpty == true
        ? level!.trim().toUpperCase()
        : null;
    _status = ConversationHubStatus.loading;
    _errorMessage = null;
    _safeNotify();

    try {
      final items = await _repository.getScenarios(level: _activeLevel);
      _scenarios = items;
      _status = items.isEmpty
          ? ConversationHubStatus.empty
          : ConversationHubStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ConversationHubStatus.error;
    } catch (_) {
      _errorMessage = 'Không thể tải danh sách tình huống. Vui lòng thử lại.';
      _status = ConversationHubStatus.error;
    } finally {
      _safeNotify();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
