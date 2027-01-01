import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/models/user_profile.dart';
import '../../auth/repositories/auth_repository.dart';
import '../models/home_dashboard.dart';
import 'home_repository.dart';

class ApiHomeRepository implements HomeRepository {
  final AuthRepository authRepository;
  final ApiClient apiClient;

  ApiHomeRepository({required this.authRepository, required this.apiClient});

  @override
  Future<HomeDashboard> fetchDashboard() async {
    final results = await Future.wait<Object?>([
      authRepository.getCurrentUser(),
      apiClient.get('/me/progress'),
      apiClient.get('/roadmap'),
    ]);

    final user = results[0] as UserProfile?;
    if (user == null) {
      throw const ApiException(
        code: 'PROFILE_NOT_FOUND',
        message: 'Không tìm thấy hồ sơ người dùng.',
      );
    }

    final progress = _parseProgress(results[1]);
    final currentLesson = _parseCurrentLesson(results[2]);
    return HomeDashboard(
      user: user,
      progress: progress,
      currentLesson: currentLesson,
    );
  }

  ProgressSummary _parseProgress(dynamic response) {
    if (response is! Map<String, dynamic> ||
        response['level'] is! String ||
        response['completedLessons'] is! int ||
        response['totalLessons'] is! int ||
        response['completionPercent'] is! num) {
      throw const FormatException('Invalid progress response.');
    }

    final completed = response['completedLessons'] as int;
    final total = response['totalLessons'] as int;
    final percent = (response['completionPercent'] as num).toDouble();
    if (completed < 0 || total < completed || percent < 0 || percent > 100) {
      throw const FormatException('Invalid progress values.');
    }

    return ProgressSummary(
      level: response['level'] as String,
      completedLessons: completed,
      totalLessons: total,
      completionPercent: percent,
    );
  }

  CurrentLesson? _parseCurrentLesson(dynamic response) {
    if (response is! Map<String, dynamic> ||
        response['units'] is! List<dynamic>) {
      throw const FormatException('Invalid roadmap response.');
    }

    for (final rawUnit in response['units'] as List<dynamic>) {
      if (rawUnit is! Map<String, dynamic> ||
          rawUnit['title'] is! String ||
          rawUnit['orderIndex'] is! int ||
          rawUnit['lessons'] is! List<dynamic>) {
        throw const FormatException('Invalid roadmap unit.');
      }

      for (final rawLesson in rawUnit['lessons'] as List<dynamic>) {
        if (rawLesson is! Map<String, dynamic> ||
            rawLesson['id'] is! int ||
            rawLesson['title'] is! String ||
            rawLesson['orderIndex'] is! int ||
            rawLesson['status'] is! String) {
          throw const FormatException('Invalid roadmap lesson.');
        }

        if (rawLesson['status'] == 'AVAILABLE') {
          final id = rawLesson['id'] as int;
          if (id <= 0) {
            throw const FormatException('Invalid available lesson ID.');
          }
          return CurrentLesson(
            id: id,
            title: rawLesson['title'] as String,
            unitOrderIndex: rawUnit['orderIndex'] as int,
            lessonOrderIndex: rawLesson['orderIndex'] as int,
          );
        }
      }
    }
    return null;
  }
}
