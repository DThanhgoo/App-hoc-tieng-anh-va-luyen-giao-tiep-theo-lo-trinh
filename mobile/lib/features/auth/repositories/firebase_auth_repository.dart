import '../../../core/network/api_client.dart';
import '../models/user_profile.dart';
import '../services/firebase_auth_service.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuthService authService;
  final ApiClient apiClient;

  FirebaseAuthRepository({required this.authService, required this.apiClient});

  @override
  Stream<bool> get authStateChanges =>
      authService.authStateChanges.map((user) => user != null);

  @override
  Future<UserProfile?> getCurrentUser() async {
    if (authService.currentUser == null) return null;
    return _parseProfile(await apiClient.get('/me'));
  }

  @override
  Future<String?> getIdToken() => authService.getIdToken();

  @override
  Future<bool> isAuthenticated() async => authService.currentUser != null;

  @override
  Future<void> signIn({required String email, required String password}) {
    return authService.signIn(email: email, password: password);
  }

  @override
  Future<void> signInWithGoogle() => authService.signInWithGoogle();

  @override
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) {
    return authService.register(
      displayName: displayName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return authService.sendPasswordResetEmail(email: email);
  }

  @override
  Future<UserProfile> syncProfile() async {
    final response = await apiClient.post(
      '/me/sync',
      data: const <String, dynamic>{},
    );
    return _parseProfile(response);
  }

  @override
  Future<UserProfile> updateProfile({
    String? displayName,
    int? dailyGoalMinutes,
  }) async {
    final payload = <String, dynamic>{};
    if (displayName != null) payload['displayName'] = displayName;
    if (dailyGoalMinutes != null) {
      payload['dailyGoalMinutes'] = dailyGoalMinutes;
    }
    final response = await apiClient.patch('/me', data: payload);
    return _parseProfile(response);
  }

  @override
  Future<UserProfile> updateLearningProfile({
    required String level,
    required String source,
    required int dailyGoalMinutes,
  }) async {
    final response = await apiClient.put(
      '/me/learning-profile',
      data: {
        'level': level,
        'source': source,
        'dailyGoalMinutes': dailyGoalMinutes,
      },
    );
    return _parseProfile(response);
  }

  @override
  Future<void> signOut() => authService.signOut();

  UserProfile _parseProfile(dynamic response) {
    if (response is! Map<String, dynamic> ||
        response['id'] is! int ||
        response['displayName'] is! String ||
        response['email'] is! String ||
        response['dailyGoalMinutes'] is! int ||
        (response['level'] != null && response['level'] is! String)) {
      throw const FormatException('Invalid user profile response.');
    }
    return UserProfile.fromJson(response);
  }
}
