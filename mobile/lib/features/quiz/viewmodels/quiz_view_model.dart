import 'package:flutter/foundation.dart';

import '../../roadmap/repositories/learning_repository.dart';
import '../../roadmap/models/learning_models.dart';
import '../../roadmap/viewmodels/load_view_model.dart';
import '../models/question.dart';

class QuizViewModel extends ChangeNotifier {
  final LearningRepository repo;
  final List<Question> questions;
  final int? lessonId;
  QuizViewModel(this.repo, this.questions, this.lessonId);
  // Mỗi câu chỉ giữ một mã đáp án, chọn lại sẽ thay giá trị cũ.
  final answers = <int, int>{};
  int index = 0;
  bool busy = false;
  bool _disposed = false;
  String? error;
  Attempt? result;
  StudyProgress? progress;
  Question get current => questions[index];
  bool get ready =>
      answers.length == questions.length && !busy && result == null;

  void choose(int option) {
    if (busy || result != null || !current.options.containsKey(option)) return;
    answers[current.id] = option;
    notifyListeners();
  }

  void move(int delta) {
    final target = index + delta;
    if (busy || target < 0 || target >= questions.length) return;
    index = target;
    notifyListeners();
  }

  Future<void> submit() async {
    if (!ready) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      result = await repo.submit(lessonId, answers);
      if (lessonId != null && !_disposed) {
        notifyListeners();
        // Đã có điểm thì lỗi tải tiến độ không được dẫn tới nộp lại.
        try {
          progress = await repo.progress();
        } catch (_) {
          error = 'Chưa tải được tiến độ. Chọn Xem tiến độ để thử lại.';
        }
      }
    } catch (e) {
      error = learningError(e);
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
