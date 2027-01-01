import '../models/user_profile.dart';

abstract class AuthRepository {
  Stream<bool> get authStateChanges;
  Future<UserProfile?> getCurrentUser();
  Future<String?> getIdToken();
  Future<bool> isAuthenticated();
  Future<void> signIn({required String email, required String password});
  Future<void> signInWithGoogle();
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  });
  Future<void> sendPasswordResetEmail({required String email});
  Future<UserProfile> syncProfile();
  Future<UserProfile> updateProfile({
    String? displayName,
    int? dailyGoalMinutes,
  });
  Future<UserProfile> updateLearningProfile({
    required String level,
    required String source,
    required int dailyGoalMinutes,
  });
  Future<void> signOut();
}
