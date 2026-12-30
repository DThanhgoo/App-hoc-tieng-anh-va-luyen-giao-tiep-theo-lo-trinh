import '../models/user_profile.dart';

abstract class AuthRepository {
  Future<UserProfile?> getCurrentUser();
  Future<String?> getIdToken();
  Future<bool> isAuthenticated();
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
