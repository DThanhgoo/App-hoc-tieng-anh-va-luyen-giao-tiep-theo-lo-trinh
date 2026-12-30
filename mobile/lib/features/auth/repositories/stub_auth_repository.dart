import '../models/user_profile.dart';
import 'auth_repository.dart';

/// Explicit stub repository for development and UI layout testing prior to FE-06 Firebase configuration.
class StubAuthRepository implements AuthRepository {
  UserProfile? _currentUser;
  String? _token;

  StubAuthRepository({UserProfile? initialUser, String? initialToken})
    : _currentUser = initialUser,
      _token = initialToken;

  @override
  Future<UserProfile?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<String?> getIdToken() async {
    return _token;
  }

  @override
  Future<bool> isAuthenticated() async {
    return _currentUser != null;
  }

  @override
  Future<UserProfile> syncProfile() async {
    _currentUser ??= const UserProfile(
      id: 1,
      displayName: 'Học viên (Stub)',
      email: 'learner@example.test',
      level: null,
      dailyGoalMinutes: 15,
    );
    _token ??= 'stub_bearer_token';
    return _currentUser!;
  }

  @override
  Future<UserProfile> updateProfile({
    String? displayName,
    int? dailyGoalMinutes,
  }) async {
    if (_currentUser == null) {
      throw Exception('Người dùng chưa đăng nhập');
    }
    _currentUser = _currentUser!.copyWith(
      displayName: displayName,
      dailyGoalMinutes: dailyGoalMinutes,
    );
    return _currentUser!;
  }

  @override
  Future<UserProfile> updateLearningProfile({
    required String level,
    required String source,
    required int dailyGoalMinutes,
  }) async {
    if (_currentUser == null) {
      throw Exception('Người dùng chưa đăng nhập');
    }
    _currentUser = _currentUser!.copyWith(
      level: level,
      dailyGoalMinutes: dailyGoalMinutes,
    );
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _token = null;
  }

  void setStubUser(UserProfile? user, {String? token}) {
    _currentUser = user;
    _token = token;
  }
}
