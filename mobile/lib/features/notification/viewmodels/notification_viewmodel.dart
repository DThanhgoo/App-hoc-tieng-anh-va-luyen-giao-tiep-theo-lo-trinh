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
  Future<void>? _registrationInFlight;
  bool _profileReady = false;
  bool _optedIn = false;
  bool _isRegistered = false;
  bool _isSyncing = false;
  bool _initialMessageChecked = false;
  int _sessionGeneration = 0;

  NotificationViewModel(
    this._repository,
    this._service,
    this._currentUserId, {
    Future<SharedPreferences> Function()? loadPreferences,
  }) : _loadPreferences = loadPreferences ?? SharedPreferences.getInstance {
    _tokenSubscription = _service.onTokenRefresh.listen(
      _onTokenRefresh,
      onError: (Object error) {
        if (_profileReady && _optedIn) {
          _setError('Không thể cập nhật mã thông báo thiết bị.');
        }
      },
    );
    _foregroundSubscription = _service.onForegroundMessage.listen(
      _onNotificationReceived,
      onError: (Object error) {
        if (_profileReady) {
          _setError('Không thể nhận thông báo khi ứng dụng đang mở.');
        }
      },
    );
    _openedSubscription = _service.onNotificationOpened.listen(
      _onNotificationReceived,
      onError: (Object error) {
        if (_profileReady) _setError('Không thể mở thông báo.');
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
    final isNewUser = _userId != userId;
    final generation = isNewUser ? ++_sessionGeneration : _sessionGeneration;

    if (isNewUser) {
      _profileReady = false;
      _optedIn = false;
      _isRegistered = false;
      _registeredToken = null;
      _latestForegroundMessage = null;
    }

    _userId = userId;
    try {
      final preferences = await _loadPreferences();
      if (!_isCurrentUser(generation, userId)) return;
      _optedIn = preferences.getBool(_preferenceKey(userId)) ?? false;
      _profileReady = true;
    } catch (error) {
      if (_isCurrentUser(generation, userId)) {
        _setError('Không thể tải tùy chọn nhắc học đã lưu trên thiết bị.');
      }
      return;
    }
    if (!_isCurrentSession(generation, userId)) return;
    if (_cleanupToken != null && _cleanupUserId != userId) {
      await refreshPermissionStatus();
      if (!_isCurrentSession(generation, userId)) return;
      _errorMessage = 'Thiết bị chưa được gỡ khỏi tài khoản trước đó; nhắc học sẽ tạm dừng.';
      notifyListeners();
      return;
    }
    await refreshPermissionStatus();
    if (!_isCurrentSession(generation, userId)) return;
    if (_permissionGranted && _optedIn) {
      await _registerCurrentToken();
      if (!_isCurrentSession(generation, userId)) return;
    }
    if (!_initialMessageChecked) {
      _initialMessageChecked = true;
      try {
        final message = await _service.getInitialMessage();
        if (_canReceiveMessages(generation, userId) && message != null) {
          _latestForegroundMessage = message;
          notifyListeners();
        }
      } catch (error) {
        if (_isCurrentSession(generation, userId)) {
          _setError('Không thể xử lý thông báo đã mở ứng dụng.');
        }
      }
    }
  }

  Future<void> refreshPermissionStatus() async {
    final userId = _userId;
    final generation = _sessionGeneration;
    try {
      final status = await _service.permissionStatus();
      if (userId == null || !_isCurrentSession(generation, userId)) return;
      _permissionStatus = status;
      _errorMessage = null;
      if (_permissionGranted && _optedIn && _profileReady) {
        unawaited(_registerCurrentToken());
      }
    } catch (error) {
      if (userId != null && _isCurrentSession(generation, userId)) {
        _errorMessage = 'Không thể kiểm tra quyền thông báo. Vui lòng thử lại.';
      }
    }
    if (userId != null && _isCurrentSession(generation, userId)) {
      notifyListeners();
    }
  }

  Future<bool> openNotificationSettings() =>
      _service.openNotificationSettings();

  Future<void> enableReminders() async {
    final userId = _userId;
    if (!_profileReady || userId == null) {
      _setError('Hãy đăng nhập và đồng bộ hồ sơ trước khi bật nhắc học.');
      return;
    }
    final generation = _sessionGeneration;

    _optedIn = true;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final preferences = await _loadPreferences();
      await preferences.setBool(_preferenceKey(userId), true);
      if (!_isCurrentSession(generation, userId)) return;
      final permissionStatus = await _service.requestPermission();
      if (!_isCurrentSession(generation, userId)) return;
      _permissionStatus = permissionStatus;
      if (!_permissionGranted) {
        _isRegistered = false;
        _errorMessage = 'Quyền thông báo chưa được cấp. Hãy cho phép trong cài đặt thiết bị.';
        return;
      }
      await _registerCurrentToken();
    } catch (error) {
      if (_isCurrentSession(generation, userId)) {
        _isRegistered = false;
        _errorMessage =
            'Không thể bật nhắc học hoặc đồng bộ thiết bị. Hãy thử lại.';
      }
    } finally {
      if (_sessionGeneration == generation) {
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  Future<void> disableReminders() async {
    final userId = _userId;
    final wasOptedIn = _optedIn;
    final generation = ++_sessionGeneration;
    _optedIn = false;
    _isRegistered = false;
    _latestForegroundMessage = null;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();
    String? preferenceError;
    if (userId != null) {
      try {
        final preferences = await _loadPreferences();
        await preferences.setBool(_preferenceKey(userId), false);
      } catch (error) {
        preferenceError = 'Không thể lưu tùy chọn tắt nhắc học trên thiết bị.';
      }
    }
    if (_sessionGeneration != generation) return;
    _errorMessage = preferenceError;
    notifyListeners();

    try {
      final hadPendingRegistration = await _waitForRegistration();
      if (!_isCurrentGeneration(generation, userId)) return;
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
      if (tokens.isEmpty && wasOptedIn && !hadPendingRegistration) {
        final token = await _service.getToken();
        if (!_isCurrentGeneration(generation, userId)) return;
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
      if (!_isCurrentGeneration(generation, userId)) return;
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
      if (!_isCurrentGeneration(generation, userId)) return;
      _cleanupToken = _registeredToken ?? _cleanupToken;
      if (_registeredToken != null) _cleanupUserId = userId;
      _errorMessage = [
        preferenceError,
        'Đã tắt nhắc học trên thiết bị nhưng chưa thể gỡ đăng ký trên máy chủ. Hãy thử lại.',
      ].whereType<String>().join(' ');
    } finally {
      if (_sessionGeneration == generation) {
        _isSyncing = false;
        notifyListeners();
      }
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
    final userId = _userId;
    final wasOptedIn = _optedIn;
    final generation = ++_sessionGeneration;
    _profileReady = false;
    _isRegistered = false;
    _latestForegroundMessage = null;
    _isSyncing = true;
    notifyListeners();
    try {
      final hadPendingRegistration = await _waitForRegistration();
      if (!_isCurrentGeneration(generation, userId)) return;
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
          wasOptedIn &&
          !hadPendingRegistration &&
          (_cleanupToken == null || _cleanupUserId == userId)) {
        final token = await _service.getToken();
        if (!_isCurrentGeneration(generation, userId)) return;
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
      if (!_isCurrentGeneration(generation, userId)) return;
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
      if (!_isCurrentGeneration(generation, userId)) return;
      _cleanupToken = _registeredToken ?? _cleanupToken;
      if (_registeredToken != null) _cleanupUserId = _userId;
      _errorMessage =
          'Không thể gỡ thiết bị khỏi tài khoản trước khi đổi phiên.';
    } finally {
      if (_sessionGeneration == generation) {
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  Future<void> _registerCurrentToken({String? refreshedToken}) async {
    final userId = _userId;
    if (userId == null || !_canStartRegistration(_sessionGeneration, userId)) {
      return;
    }
    if (_cleanupToken != null && _cleanupUserId != userId) return;
    final generation = _sessionGeneration;
    final pending = _registrationInFlight;
    if (pending != null) {
      await pending;
      if (!_canStartRegistration(generation, userId)) return;
      if (refreshedToken == null || _registeredToken == refreshedToken) return;
      return _registerCurrentToken(refreshedToken: refreshedToken);
    }
    if (!_permissionGranted) return;
    final operation = _performRegistration(generation, userId, refreshedToken);
    _registrationInFlight = operation;
    try {
      await operation;
    } finally {
      if (identical(_registrationInFlight, operation)) {
        _registrationInFlight = null;
      }
    }
  }

  Future<void> _performRegistration(
    int generation,
    String userId,
    String? refreshedToken,
  ) async {
    _isSyncing = true;
    notifyListeners();

    try {
      final token = refreshedToken ?? await _service.getToken();
      if (!_canStartRegistration(generation, userId)) return;
      if (token == null || token.isEmpty) {
        throw StateError('FCM token is unavailable.');
      }
      if (_isRegistered && _registeredToken == token) {
        _errorMessage = null;
        return;
      }
      final previousToken = _registeredToken;
      await _repository.registerDeviceToken(token);
      if (!_canStartRegistration(generation, userId)) {
        try {
          await _repository.unregisterDeviceToken(token);
        } catch (error) {
          if (_userId == userId && _currentUserId() == userId) {
            _cleanupToken = token;
            _cleanupUserId = userId;
          }
        }
        return;
      }
      _registeredToken = token;
      _isRegistered = true;
      _errorMessage = null;
      if (previousToken != null && previousToken != token) {
        try {
          await _repository.unregisterDeviceToken(previousToken);
          if (!_canStartRegistration(generation, userId)) return;
          _cleanupToken = null;
        } catch (error) {
          if (!_canStartRegistration(generation, userId)) return;
          _cleanupToken = previousToken;
          _cleanupUserId = userId;
          _errorMessage = 'Thiết bị đã đồng bộ mã mới nhưng chưa gỡ được mã cũ. Hãy thử lại.';
        }
      } else {
        _cleanupToken = null;
        _cleanupUserId = null;
      }
    } catch (error) {
      if (_canStartRegistration(generation, userId)) {
        _isRegistered = false;
        _errorMessage = 'Chưa thể đồng bộ thiết bị với máy chủ. Hãy kiểm tra kết nối và thử lại.';
      }
    } finally {
      if (_sessionGeneration == generation) {
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (!_profileReady || !_optedIn || !_permissionGranted) return;
    await _registerCurrentToken(refreshedToken: token);
  }

  Future<void> _retryCleanup() async {
    final userId = _userId;
    final generation = _sessionGeneration;
    _isSyncing = true;
    notifyListeners();
    try {
      final token = _cleanupToken!;
      if (_cleanupUserId != userId) {
        _errorMessage = 'Không thể gỡ mã của tài khoản trước khi đăng nhập lại vào tài khoản đó.';
        return;
      }
      await _repository.unregisterDeviceToken(token);
      if (!_isCurrentGeneration(generation, userId)) return;
      _cleanupToken = null;
      _cleanupUserId = null;
      if (_registeredToken == token) {
        _registeredToken = null;
        _isRegistered = false;
      }
      _errorMessage = null;
    } catch (error) {
      if (_isCurrentGeneration(generation, userId)) {
        _errorMessage = 'Chưa thể gỡ thiết bị khỏi máy chủ. Hãy thử lại.';
      }
    } finally {
      if (_sessionGeneration == generation) {
        _isSyncing = false;
        notifyListeners();
      }
    }
  }

  void _onNotificationReceived(NotificationMessage message) {
    final userId = _userId;
    if (userId == null || !_canReceiveMessages(_sessionGeneration, userId)) {
      return;
    }
    _latestForegroundMessage = message;
    notifyListeners();
  }

  bool _isCurrentSession(int generation, String userId) =>
      _isCurrentUser(generation, userId) && _profileReady;

  bool _isCurrentUser(int generation, String userId) =>
      _isCurrentGeneration(generation, userId) && _currentUserId() == userId;

  bool _isCurrentGeneration(int generation, String? userId) =>
      generation == _sessionGeneration && _userId == userId;

  bool _canStartRegistration(int generation, String userId) =>
      _isCurrentSession(generation, userId) && _optedIn && _permissionGranted;

  bool _canReceiveMessages(int generation, String userId) =>
      _canStartRegistration(generation, userId) && _isRegistered;

  Future<bool> _waitForRegistration() async {
    final pending = _registrationInFlight;
    if (pending == null) return false;
    await pending;
    return true;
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
