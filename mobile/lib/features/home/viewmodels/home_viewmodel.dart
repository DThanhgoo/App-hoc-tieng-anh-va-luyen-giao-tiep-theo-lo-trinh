import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/home_dashboard.dart';
import '../repositories/home_repository.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _homeRepository;

  HomeStatus _status = HomeStatus.initial;
  HomeDashboard? _dashboard;
  String? _errorMessage;

  HomeViewModel(this._homeRepository);

  HomeStatus get status => _status;
  HomeDashboard? get dashboard => _dashboard;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == HomeStatus.loading;

  Future<void> loadDashboard() async {
    _status = HomeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _homeRepository.fetchDashboard();
      _status = HomeStatus.loaded;
    } catch (error) {
      _errorMessage = error is ApiException
          ? error.message
          : error is FormatException
          ? 'Máy chủ trả về dữ liệu trang chủ không hợp lệ.'
          : 'Không thể tải trang chủ. Vui lòng thử lại.';
      _status = HomeStatus.error;
    } finally {
      notifyListeners();
    }
  }
}
