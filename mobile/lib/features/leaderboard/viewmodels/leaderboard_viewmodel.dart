import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/leaderboard_entry.dart';
import '../repositories/leaderboard_repository.dart';

enum LeaderboardStatus { initial, loading, loaded, error }

class LeaderboardViewModel extends ChangeNotifier {
  final LeaderboardRepository _repository;

  List<LeaderboardEntry> _entries = const [];
  LeaderboardStatus _status = LeaderboardStatus.initial;
  String? _errorMessage;

  LeaderboardViewModel(this._repository);

  List<LeaderboardEntry> get entries => List.unmodifiable(_entries);
  LeaderboardStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _status = LeaderboardStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _entries = await _repository.fetchEntries();
      _status = LeaderboardStatus.loaded;
    } catch (error) {
      _errorMessage = error is ApiException
          ? error.message
          : error is FormatException
          ? 'Máy chủ trả về bảng xếp hạng không hợp lệ.'
          : 'Không thể tải bảng xếp hạng. Vui lòng thử lại.';
      _status = LeaderboardStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> refresh() => load();
}
