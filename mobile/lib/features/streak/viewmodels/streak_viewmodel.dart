import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/streak.dart';
import '../repositories/streak_repository.dart';

enum StreakStatus { initial, loading, loaded, error }

class StreakViewModel extends ChangeNotifier {
  final StreakRepository _repository;

  Streak? _streak;
  StreakStatus _status = StreakStatus.initial;
  String? _errorMessage;

  StreakViewModel(this._repository);

  Streak? get streak => _streak;
  StreakStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isEmpty =>
      _streak != null &&
      _streak!.currentDays == 0 &&
      _streak!.longestDays == 0 &&
      _streak!.lastStudyDate == null;

  Future<void> load() async {
    _status = StreakStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _streak = await _repository.fetchStreak();
      _status = StreakStatus.loaded;
    } catch (error) {
      _errorMessage = error is ApiException
          ? error.message
          : error is FormatException
          ? 'Máy chủ trả về dữ liệu chuỗi ngày học không hợp lệ.'
          : 'Không thể tải chuỗi ngày học. Vui lòng thử lại.';
      _status = StreakStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> refresh() => load();
}
