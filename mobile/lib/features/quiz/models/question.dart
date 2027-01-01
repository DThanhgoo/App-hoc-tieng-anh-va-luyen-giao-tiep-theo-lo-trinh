import '../../roadmap/models/learning_models.dart';

class Question {
  final int id;
  final String prompt;
  final Map<int, String> options;
  Question.fromJson(Json j)
    : id = positive(j['id']),
      prompt = field(j, 'prompt'),
      options = {
        for (final o in rows(j, 'options')) positive(o['id']): field(o, 'text'),
      } {
    if (j['type'] != 'SINGLE_CHOICE' || options.length < 2) {
      throw const FormatException('question');
    }
  }
}

class Attempt {
  final int id, correct, total;
  final String? recommendation;
  final num? score;
  final bool? passed, completed;
  final int? nextId;
  Attempt.fromJson(Json j, {required bool placement})
    : id = positive(j['attemptId']),
      correct = j['correctCount'] as int,
      total = positive(j['totalQuestions']),
      recommendation = placement ? levelOf(j['recommendedLevel']) : null,
      score = placement ? null : percent(j['scorePercent']),
      passed = placement ? null : j['passed'] as bool,
      completed = placement ? null : j['lessonCompleted'] as bool,
      nextId = placement || j['unlockedLessonId'] == null
          ? null
          : positive(j['unlockedLessonId']) {
    if (correct < 0 || correct > total) {
      throw const FormatException('correctCount');
    }
  }
}
