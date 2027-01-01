import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notification_message.dart';
import '../models/notification_permission_status.dart';
import '../repositories/notification_repository.dart';
import '../services/notification_service.dart';

class NotificationViewModel extends ChangeNotifier {
  final NotificationRepository _repository;
  final NotificationService _service;
  final Future<SharedPreferences> Function() _loadPreferences;
  final String? Function() _currentUserId;

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<NotificationMessage>? _foregroundSubscription;
  StreamSubscription<NotificationMessage>? _openedSubscription;
  NotificationPermissionStatus _permissionStatus =
      NotificationPermissionStatus.unknown;
  NotificationMessage? _latestForegroundMessage;
  String? _errorMessage;
  String? _userId;
  String? _registeredToken;
  String? _cleanupToken;
  String? _cleanupUserId;
  bool _profileReady = false;
  bool _optedIn = false;
  bool _isRegistered = false;
  bool _isSyncing = false;
  bool _initialMessageChecked = false;

  NotificationViewModel(
    this._repository,
    this._service,
    this._currentUserId, {
    Future<SharedPreferences> Function()? loadPreferences,
  }) : _loadPreferences = loadPreferences ?? SharedPreferences.getInstance {
    _tokenSubscription = _service.onTokenRefresh.listen(
      _onTokenRefresh,
      onError: (Object error) {
        _setError('Không thể cập nhật mã thông báo thiết bị.');
      },
    );
    _foregroundSubscription = _service.onForegroundMessage.listen(
      (message) {
        _latestForegroundMessage = message;
        notifyListeners();
      },
      onError: (Object error) {
        _setError('Không thể nhận thông báo khi ứng dụng đang mở.');
      },
    );
    _openedSubscription = _service.onNotificationOpened.listen(
      (message) {
        _latestForegroundMessage = message;
        notifyListeners();
      },
      onError: (Object error) {
        _setError('Không thể mở thông báo.');
      },
    );
  }

  NotificationPermissionStatus get permissionStatus => _permissionStatus;
  NotificationMessage? get latestMessage => _latestForegroundMessage;
  String? get errorMessage => _errorMessage;
  bool get isOptedIn => _optedIn;
  bool get isRegistered => _isRegistered;
  bool get isSyncing => _isSyncing;
  bool get isProfileReady => _profileReady;
  bool get needsCleanup => _cleanupToken != null;

  Future<void> onProfileSynced() async {
    final userId = _currentUserId();
    if (userId == null) return;

    if (_userId != userId) {
      _profileReady = false;
      _isRegistered = false;
      _registeredToken = null;
      _latestForegroundMessage = null;
    }

    _userId = userId;
    _profileReady = true;
    try {
      final preferences = await _loadPreferences();
      _optedIn = preferences.getBool(_preferenceKey(userId)) ?? false;
    } catch (error) {
      _setError('Không thể tải tùy chọn nhắc học đã lưu trên thiết bị.');
      return;
    }
    if (_cleanupToken != null && _cleanupUserId != userId) {
      await refreshPermissionStatus();
      _errorMessage = 'Thiết bị chưa được gỡ khỏi tài khoản trước đó; nhắc học sẽ tạm dừng.';
      notifyListeners();
      return;
    }
    await refreshPermissionStatus();
    if (!_initialMessageChecked) {
      _initialMessageChecked = true;
      try {
        _latestForegroundMessage = await _service.getInitialMessage();
        notifyListeners();
      } catch (error) {
        _setError('Không thể xử lý thông báo đã mở ứng dụng.');
      }
    }
  }

  Future<void> refreshPermissionStatus() async {
    try {
      _permissionStatus = await _service.permissionStatus();
      _errorMessage = null;
      if (_permissionGranted && _optedIn && _profileReady) {
        unawaited(_registerCurrentToken());
      }
    } catch (error) {
      _errorMessage = 'Không thể kiểm tra quyền thông báo. Vui lòng thử lại.';
    }
    notifyListeners();
  }

  Future<bool> openNotificationSettings() =>
      _service.openNotificationSettings();

  Future<void> enableReminders() async {
    final userId = _userId;
    if (!_profileReady || userId == null) {
      _setError('Hãy đăng nhập và đồng bộ hồ sơ trước khi bật nhắc học.');
      return;
    }

    _optedIn = true;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final preferences = await _loadPreferences();
      await preferences.setBool(_preferenceKey(userId), true);
      _permissionStatus = await _service.requestPermission();
      if (!_permissionGranted) {
        _isRegistered = false;
        _errorMessage = 'Quyền thông báo chưa được cấp. Hãy cho phép trong cài đặt thiết bị.';
        return;
      }
      await _registerCurrentToken();
    } catch (error) {
      _isRegistered = false;
      _errorMessage =
          'Không thể bật nhắc học hoặc đồng bộ thiết bị. Hãy thử lại.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> disableReminders() async {
    final userId = _userId;
    _optedIn = false;
    _isRegistered = false;
    _isSyncing = true;
    _errorMessage = null;
    String? preferenceError;
    if (userId != null) {
      try {
        final preferences = await _loadPreferences();
        await preferences.setBool(_preferenceKey(userId), false);
      } catch (error) {
        preferenceError = 'Không thể lưu tùy chọn tắt nhắc học trên thiết bị.';
      }
    }
    _errorMessage = preferenceError;
    notifyListeners();

    try {
      final pendingForeignToken = _cleanupUserId != userId
          ? _cleanupToken
          : null;
      final pendingForeignUserId = pendingForeignToken == null
          ? null
          : _cleanupUserId;
      final tokens = <String>{
        ?_registeredToken,
        if (_cleanupUserId == userId) ?_cleanupToken,
      };
      if (tokens.isEmpty) {
        final token = await _service.getToken();
        if (token != null) tokens.add(token);
      }
      String? failedToken;
      for (final token in tokens) {
        try {
          await _repository.unregisterDeviceToken(token);
        } catch (error) {
          failedToken ??= token;
        }
      }
      _registeredToken = null;
      _cleanupToken = failedToken ?? pendingForeignToken;
      _cleanupUserId = failedToken != null ? userId : pendingForeignUserId;
      if (failedToken != null) {
        _errorMessage = [
          preferenceError,
          'Đã tắt nhắc học trên thiết bị nhưng chưa thể gỡ đăng ký trên máy chủ. Hãy thử lại.',
        ].whereType<String>().join(' ');
      } else if (pendingForeignToken != null) {
        _errorMessage = 'Thiết bị chưa được gỡ khỏi tài khoản trước đó; nhắc học sẽ tạm dừng.';
      }
    } catch (error) {
      _cleanupToken = _registeredToken ?? _cleanupToken;
      if (_registeredToken != null) _cleanupUserId = userId;
      _errorMessage = [
        preferenceError,
        'Đã tắt nhắc học trên thiết bị nhưng chưa thể gỡ đăng ký trên máy chủ. Hãy thử lại.',
      ].whereType<String>().join(' ');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    if (_cleanupToken != null) {
      if (_cleanupUserId != _userId) {
        _setError(
          'Không thể gỡ mã của tài khoản trước khi đăng nhập lại vào tài khoản đó.',
        );
        return;
      }
      await _retryCleanup();
      return;
    }
    if (_optedIn && _profileReady) {
      await enableReminders();
      return;
    }
    await refreshPermissionStatus();
  }

  Future<void> prepareForAuthChange() async {
    _profileReady = false;
    _isRegistered = false;
    _isSyncing = true;
    notifyListeners();
    try {
      final userId = _userId;
      final pendingForeignToken = _cleanupUserId != userId
          ? _cleanupToken
          : null;
      final pendingForeignUserId = pendingForeignToken == null
          ? null
          : _cleanupUserId;
      final tokens = <String>{
        ?_registeredToken,
        if (_cleanupUserId == userId) ?_cleanupToken,
      };
      if (tokens.isEmpty &&
          _optedIn &&
          (_cleanupToken == null || _cleanupUserId == userId)) {
        final token = await _service.getToken();
        if (token != null) tokens.add(token);
      }
      String? failedToken;
      for (final token in tokens) {
        try {
          await _repository
              .unregisterDeviceToken(token)
              .timeout(const Duration(seconds: 2));
        } catch (error) {
          failedToken ??= token;
        }
      }
      _registeredToken = null;
      _cleanupToken = failedToken ?? pendingForeignToken;
      _cleanupUserId = failedToken != null ? userId : pendingForeignUserId;
      if (failedToken != null) {
        _errorMessage =
            'Không thể gỡ thiết bị khỏi tài khoản trước khi đổi phiên.';
      } else if (pendingForeignToken != null) {
        _errorMessage = 'Thiết bị chưa được gỡ khỏi tài khoản trước đó; nhắc học sẽ tạm dừng.';
      }
    } catch (error) {
      _cleanupToken = _registeredToken ?? _cleanupToken;
      if (_registeredToken != null) _cleanupUserId = _userId;
      _errorMessage =
          'Không thể gỡ thiết bị khỏi tài khoản trước khi đổi phiên.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _registerCurrentToken({String? refreshedToken}) async {
    final userId = _userId;
    if (!_profileReady || userId == null || !_optedIn) return;
    if (_cleanupToken != null && _cleanupUserId != userId) return;
    _isSyncing = true;
    notifyListeners();

    try {
      final token = refreshedToken ?? await _service.getToken();
      if (token == null || token.isEmpty) {
        throw StateError('FCM token is unavailable.');
      }
      if (_isRegistered && _registeredToken == token) {
        _errorMessage = null;
        return;
      }
      final previousToken = _registeredToken;
      await _repository.registerDeviceToken(token);
      _registeredToken = token;
      _isRegistered = true;
      _errorMessage = null;
      if (previousToken != null && previousToken != token) {
        try {
          await _repository.unregisterDeviceToken(previousToken);
          _cleanupToken = null;
        } catch (error) {
          _cleanupToken = previousToken;
          _cleanupUserId = userId;
          _errorMessage = 'Thiết bị đã đồng bộ mã mới nhưng chưa gỡ được mã cũ. Hãy thử lại.';
        }
      } else {
        _cleanupToken = null;
        _cleanupUserId = null;
      }
    } catch (error) {
      _isRegistered = false;
      _errorMessage = 'Chưa thể đồng bộ thiết bị với máy chủ. Hãy kiểm tra kết nối và thử lại.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (!_profileReady || !_optedIn) return;
    await _registerCurrentToken(refreshedToken: token);
  }

  Future<void> _retryCleanup() async {
    _isSyncing = true;
    notifyListeners();
    try {
      final token = _cleanupToken!;
      if (_cleanupUserId != _userId) {
        _errorMessage = 'Không thể gỡ mã của tài khoản trước khi đăng nhập lại vào tài khoản đó.';
        return;
      }
      await _repository.unregisterDeviceToken(token);
      _cleanupToken = null;
      _cleanupUserId = null;
      if (_registeredToken == token) {
        _registeredToken = null;
        _isRegistered = false;
      }
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Chưa thể gỡ thiết bị khỏi máy chủ. Hãy thử lại.';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  bool get _permissionGranted =>
      _permissionStatus == NotificationPermissionStatus.authorized ||
      _permissionStatus == NotificationPermissionStatus.provisional;

  String _preferenceKey(String userId) =>
      'notification_reminders_opt_in_$userId';

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _tokenSubscription?.cancel();
    _foregroundSubscription?.cancel();
    _openedSubscription?.cancel();
    super.dispose();
  }
}
