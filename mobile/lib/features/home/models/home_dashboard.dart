import '../../auth/models/user_profile.dart';

class HomeDashboard {
  final UserProfile user;
  final ProgressSummary progress;
  final CurrentLesson? currentLesson;

  const HomeDashboard({
    required this.user,
    required this.progress,
    required this.currentLesson,
  });
}

class ProgressSummary {
  final String level;
  final int completedLessons;
  final int totalLessons;
  final double completionPercent;

  const ProgressSummary({
    required this.level,
    required this.completedLessons,
    required this.totalLessons,
    required this.completionPercent,
  });
}

class CurrentLesson {
  final int id;
  final String title;
  final int unitOrderIndex;
  final int lessonOrderIndex;

  const CurrentLesson({
    required this.id,
    required this.title,
    required this.unitOrderIndex,
    required this.lessonOrderIndex,
  });
}
