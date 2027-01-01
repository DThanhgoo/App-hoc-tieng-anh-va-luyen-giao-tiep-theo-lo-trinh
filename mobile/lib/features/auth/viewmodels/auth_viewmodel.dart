import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/google_auth_failure.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final Future<void> Function()? _beforeAuthChange;
  final Future<void> Function()? _onProfileSynced;

  StreamSubscription<bool>? _authSubscription;
  AuthStatus _status = AuthStatus.initial;
  UserProfile? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isProfileLoading = false;
  bool _firebaseSessionExists = false;
  bool _handlingAuthAction = false;
  int _authSessionGeneration = 0;

  AuthViewModel(
    this._authRepository, {
    this._beforeAuthChange,
    this._onProfileSynced,
  });

  AuthStatus get status => _status;
  UserProfile? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading || _status == AuthStatus.loading;
  bool get isGoogleLoading => _isGoogleLoading;
  bool get isProfileLoading => _isProfileLoading;
  bool get canSignOut => _firebaseSessionExists;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _currentUser != null;

  Future<void> start() async {
    _authSubscription ??= _authRepository.authStateChanges.listen(
      _onAuthStateChanged,
      onError: (Object error) {
        _errorMessage = _messageForError(error);
        _status = AuthStatus.error;
        notifyListeners();
      },
    );
    await checkAuthState();
  }

  void _onAuthStateChanged(bool authenticated) {
    _firebaseSessionExists = authenticated;
    if (_handlingAuthAction) return;
    if (!authenticated) {
      _authSessionGeneration++;
      _currentUser = null;
      _errorMessage = null;
      _status = AuthStatus.unauthenticated;
      _isLoading = false;
      notifyListeners();
    } else if (_status == AuthStatus.loading) {
      return;
    } else if (_status == AuthStatus.unauthenticated) {
      unawaited(syncProfile());
    }
  }

  Future<void> checkAuthState() async {
    final generation = ++_authSessionGeneration;
    _status = AuthStatus.loading;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final authenticated = await _authRepository.isAuthenticated();
      if (!_isCurrentAuthGeneration(generation)) return;
      _firebaseSessionExists = authenticated;
      if (authenticated) {
        final profile = await _authRepository.syncProfile();
        if (!_isCurrentAuthGeneration(generation)) return;
        _currentUser = profile;
        _status = AuthStatus.authenticated;
        await _notifyProfileSynced();
      } else {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
      }
    } catch (error) {
      if (_isCurrentAuthGeneration(generation)) {
        _errorMessage = _messageForError(error);
        _status = AuthStatus.error;
      }
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    final generation = ++_authSessionGeneration;
    _beginOperation();
    _handlingAuthAction = true;

    try {
      await _prepareAuthChange();
      if (!_isCurrentAuthGeneration(generation)) return false;
      await _authRepository.signIn(email: email, password: password);
      if (!_isCurrentAuthGeneration(generation)) return false;
      _firebaseSessionExists = true;
      final profile = await _authRepository.syncProfile();
      if (!_isCurrentAuthGeneration(generation)) return false;
      _currentUser = profile;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      await _notifyProfileSynced();
      return true;
    } catch (error) {
      if (_isCurrentAuthGeneration(generation)) {
        _status = _firebaseSessionExists
            ? AuthStatus.error
            : AuthStatus.unauthenticated;
        if (!_firebaseSessionExists) _currentUser = null;
        _errorMessage = _messageForError(error);
      }
      return false;
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _handlingAuthAction = false;
        _endOperation();
      }
    }
  }

  Future<bool> signInWithGoogle() async {
    final generation = ++_authSessionGeneration;
    _isGoogleLoading = true;
    _beginOperation();
    _handlingAuthAction = true;

    try {
      try {
        await _prepareAuthChange();
        if (!_isCurrentAuthGeneration(generation)) return false;
        await _authRepository.signInWithGoogle();
        if (!_isCurrentAuthGeneration(generation)) return false;
        _firebaseSessionExists = true;
      } on GoogleAuthException catch (error) {
        if (!_isCurrentAuthGeneration(generation)) return false;
        if (error.failure == GoogleAuthFailure.cancelled) {
          _status = AuthStatus.unauthenticated;
          _errorMessage = null;
          return false;
        }

        _firebaseSessionExists = false;
        _status = AuthStatus.unauthenticated;
        _errorMessage = _messageForError(error);
        return false;
      } catch (error) {
        if (!_isCurrentAuthGeneration(generation)) return false;
        _firebaseSessionExists = false;
        _status = AuthStatus.unauthenticated;
        _errorMessage = _messageForError(error);
        return false;
      }

      try {
        final profile = await _authRepository.syncProfile();
        if (!_isCurrentAuthGeneration(generation)) return false;
        _currentUser = profile;
        _status = AuthStatus.authenticated;
        _errorMessage = null;
        await _notifyProfileSynced();
        return true;
      } catch (error) {
        if (_isCurrentAuthGeneration(generation)) {
          _status = AuthStatus.error;
          _errorMessage = _messageForError(error);
        }
        return false;
      }
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _handlingAuthAction = false;
        _isGoogleLoading = false;
        _endOperation();
      }
    }
  }

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final generation = ++_authSessionGeneration;
    _beginOperation();
    _handlingAuthAction = true;
    try {
      await _prepareAuthChange();
      if (!_isCurrentAuthGeneration(generation)) return false;
      await _authRepository.register(
        displayName: displayName,
        email: email,
        password: password,
      );
      if (!_isCurrentAuthGeneration(generation)) return false;
      _firebaseSessionExists = true;
      final profile = await _authRepository.syncProfile();
      if (!_isCurrentAuthGeneration(generation)) return false;
      _currentUser = profile;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      await _notifyProfileSynced();
      return true;
    } catch (error) {
      if (_isCurrentAuthGeneration(generation)) {
        _status = _firebaseSessionExists
            ? AuthStatus.error
            : AuthStatus.unauthenticated;
        _errorMessage = _messageForError(error);
      }
      return false;
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _handlingAuthAction = false;
        _endOperation();
      }
    }
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    _beginOperation();
    try {
      await _authRepository.sendPasswordResetEmail(email: email);
      return true;
    } catch (error) {
      _errorMessage = _messageForError(error);
      return false;
    } finally {
      _endOperation();
    }
  }

  Future<void> syncProfile() async {
    final generation = ++_authSessionGeneration;
    _status = AuthStatus.loading;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = await _authRepository.syncProfile();
      if (!_isCurrentAuthGeneration(generation)) return;
      _currentUser = profile;
      _status = AuthStatus.authenticated;
      await _notifyProfileSynced();
    } catch (error) {
      if (_isCurrentAuthGeneration(generation)) {
        _errorMessage = _messageForError(error);
        _status = AuthStatus.error;
      }
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadProfile() async {
    _isProfileLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = await _authRepository.getCurrentUser();
      if (profile == null) {
        throw const ApiException(
          code: 'PROFILE_NOT_FOUND',
          message: 'Không tìm thấy hồ sơ người dùng.',
        );
      }
      _currentUser = profile;
    } catch (error) {
      _errorMessage = _messageForError(error);
    } finally {
      _isProfileLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    required int dailyGoalMinutes,
  }) async {
    _beginOperation();

    try {
      _currentUser = await _authRepository.updateProfile(
        displayName: displayName,
        dailyGoalMinutes: dailyGoalMinutes,
      );
      _errorMessage = null;
      return true;
    } catch (error) {
      _errorMessage = _messageForError(error);
      return false;
    } finally {
      _endOperation();
    }
  }

  Future<void> updateLearningProfile({
    required String level,
    required String source,
    required int dailyGoalMinutes,
  }) async {
    _beginOperation();

    try {
      _currentUser = await _authRepository.updateLearningProfile(
        level: level,
        source: source,
        dailyGoalMinutes: dailyGoalMinutes,
      );
      _status = AuthStatus.authenticated;
    } catch (error) {
      _errorMessage = _messageForError(error);
      _status = AuthStatus.error;
    } finally {
      _endOperation();
    }
  }

  Future<bool> signOut() async {
    final generation = ++_authSessionGeneration;
    _beginOperation();
    _handlingAuthAction = true;

    try {
      await _prepareAuthChange();
      if (!_isCurrentAuthGeneration(generation)) return false;
      await _authRepository.signOut();
      if (!_isCurrentAuthGeneration(generation)) return false;
      _firebaseSessionExists = false;
      _currentUser = null;
      _errorMessage = null;
      _status = AuthStatus.unauthenticated;
      return true;
    } catch (error) {
      if (_isCurrentAuthGeneration(generation)) {
        _errorMessage = _messageForError(error);
        _status = AuthStatus.error;
      }
      return false;
    } finally {
      if (_isCurrentAuthGeneration(generation)) {
        _handlingAuthAction = false;
        _endOperation();
      }
    }
  }

  void _beginOperation() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _prepareAuthChange() async {
    await _beforeAuthChange?.call();
  }

  Future<void> _notifyProfileSynced() async {
    await _onProfileSynced?.call();
  }

  void _endOperation() {
    _isLoading = false;
    notifyListeners();
  }

  bool _isCurrentAuthGeneration(int generation) =>
      generation == _authSessionGeneration;

  String _messageForError(Object error) {
    if (error is ApiException) return error.message;
    if (error is GoogleAuthException) {
      return switch (error.failure) {
        GoogleAuthFailure.cancelled => '',
        GoogleAuthFailure.configuration => 'Google Sign-In chưa được cấu hình đầy đủ. Hãy kiểm tra OAuth client và SHA-1 Android.',
        GoogleAuthFailure.unavailable =>
          'Không thể mở màn hình đăng nhập Google. Vui lòng thử lại.',
        GoogleAuthFailure.unknown =>
          'Không thể đăng nhập bằng Google. Vui lòng thử lại.',
      };
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Địa chỉ email không hợp lệ.';
        case 'user-disabled':
          return 'Tài khoản này đã bị vô hiệu hóa.';
        case 'user-not-found':
        case 'wrong-password':
          return 'Email hoặc mật khẩu không chính xác.';
        case 'invalid-credential':
          return 'Thông tin xác thực không hợp lệ. Vui lòng thử lại.';
        case 'email-already-in-use':
          return 'Email này đã được đăng ký.';
        case 'weak-password':
          return 'Mật khẩu chưa đáp ứng yêu cầu bảo mật.';
        case 'network-request-failed':
          return 'Không thể kết nối Firebase. Hãy kiểm tra mạng và thử lại.';
        case 'too-many-requests':
          return 'Bạn đã thử quá nhiều lần. Vui lòng thử lại sau.';
        case 'operation-not-allowed':
          return 'Phương thức đăng nhập này chưa được bật trên Firebase.';
        default:
          return 'Không thể xác thực tài khoản. Vui lòng thử lại.';
      }
    }
    if (error is FormatException) {
      return 'Máy chủ trả về dữ liệu hồ sơ không hợp lệ.';
    }
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
