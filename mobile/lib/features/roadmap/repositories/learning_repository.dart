import '../../../core/network/api_client.dart';
import '../../quiz/models/question.dart';
import '../models/learning_models.dart';

class LearningRepository {
  final ApiClient api;
  LearningRepository(this.api);
  Future<Roadmap> roadmap() async =>
      Roadmap.fromJson(await api.get('/roadmap'));
  Future<StudyProgress> progress() async =>
      StudyProgress.fromJson(await api.get('/me/progress'));

  Future<ProgressSummary> summary() async {
    final current = await progress();
    Roadmap? map;
    if (current.total > 0) {
      try {
        final loaded = await roadmap();
        if (loaded.level == current.level) map = loaded;
      } catch (_) {
        // Vẫn hiển thị tổng tiến độ khi thiếu chi tiết từng chương.
      }
    }
    return ProgressSummary(current, map);
  }

  Future<LessonDetail> lesson(int id) async {
    final detail = LessonDetail.fromJson(
      await api.get('/lessons/${positive(id)}'),
    );
    if (detail.id != id) throw const FormatException('lessonId');
    return detail;
  }

  // Không có lessonId nghĩa là bài kiểm tra đầu vào.
  Future<List<Question>> questions(int? lessonId) async {
    final path = lessonId == null
        ? '/placement/questions'
        : '/lessons/${positive(lessonId)}/quiz';
    final items = rows(await api.get(path), 'items');
    if (lessonId == null && items.length != 20) {
      throw const FormatException('placement');
    }
    return items.map(Question.fromJson).toList();
  }

  Future<Attempt> submit(int? lessonId, Map<int, int> answers) async {
    final path = lessonId == null
        ? '/placement/attempts'
        : '/lessons/${positive(lessonId)}/attempts';
    final response = await api.post(
      path,
      data: {
        'answers': [
          for (final a in answers.entries)
            {'questionId': a.key, 'optionId': a.value},
        ],
      },
    );
    final result = Attempt.fromJson(response, placement: lessonId == null);
    if (result.total != answers.length) {
      throw const FormatException('totalQuestions');
    }
    return result;
  }
}
