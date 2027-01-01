import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/listening_models.dart';
import '../repositories/listening_repository.dart';

enum ListeningStatus {
  initial,
  loading,
  ready,
  empty,
  submitting,
  submitted,
  error,
}

class ListeningViewModel extends ChangeNotifier {
  final ListeningRepository _repository;
  final int lessonId;

  ListeningStatus _status = ListeningStatus.initial;
  List<ListeningQuestion> _questions = const [];
  int _currentIndex = 0;
  final Map<int, int> _selectedOptionsByQuestionId = {};
  ListeningResult? _result;
  String? _errorMessage;
  String? _submitErrorMessage;
  bool _isDisposed = false;

  ListeningViewModel({required this._repository, required this.lessonId});

  ListeningStatus get status => _status;
  List<ListeningQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  ListeningResult? get result => _result;
  String? get errorMessage => _errorMessage;
  String? get submitErrorMessage => _submitErrorMessage;

  bool get isSubmitting => _status == ListeningStatus.submitting;
  bool get isSubmitted =>
      _status == ListeningStatus.submitted && _result != null;
  int get totalQuestions => _questions.length;

  ListeningQuestion? get currentQuestion =>
      (_questions.isNotEmpty && _currentIndex < _questions.length)
      ? _questions[_currentIndex]
      : null;

  int? selectedOptionFor(int questionId) =>
      _selectedOptionsByQuestionId[questionId];

  bool get hasSelectionForCurrentQuestion {
    final question = currentQuestion;
    if (question == null) return false;
    return _selectedOptionsByQuestionId.containsKey(question.id);
  }

  int get answeredCount => _selectedOptionsByQuestionId.length;

  bool get allQuestionsAnswered =>
      _questions.isNotEmpty &&
      _questions.every((q) => _selectedOptionsByQuestionId.containsKey(q.id));

  bool get canGoPrevious => _currentIndex > 0 && !isSubmitting;
  bool get canGoNext =>
      _questions.isNotEmpty &&
      _currentIndex < _questions.length - 1 &&
      !isSubmitting;

  double get progressValue {
    if (_questions.isEmpty) return 0;
    return (_currentIndex + 1) / _questions.length;
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadQuestions() async {
    _status = ListeningStatus.loading;
    _errorMessage = null;
    _submitErrorMessage = null;
    _result = null;
    _selectedOptionsByQuestionId.clear();
    _currentIndex = 0;
    _safeNotify();

    try {
      final items = await _repository.getListeningQuestions(lessonId);
      _questions = items;
      _status = items.isEmpty ? ListeningStatus.empty : ListeningStatus.ready;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ListeningStatus.error;
    } catch (_) {
      _errorMessage = 'Không thể tải bài luyện nghe. Vui lòng thử lại.';
      _status = ListeningStatus.error;
    } finally {
      _safeNotify();
    }
  }

  void selectOption(int questionId, int optionId) {
    if (isSubmitting || isSubmitted) return;
    _selectedOptionsByQuestionId[questionId] = optionId;
    _submitErrorMessage = null;
    _safeNotify();
  }

  void previousQuestion() {
    if (!canGoPrevious) return;
    _currentIndex--;
    _safeNotify();
  }

  void nextQuestion() {
    if (!canGoNext) return;
    _currentIndex++;
    _safeNotify();
  }

  Future<bool> submitAnswers() async {
    if (!allQuestionsAnswered || isSubmitting) return false;

    _status = ListeningStatus.submitting;
    _submitErrorMessage = null;
    _safeNotify();

    final submissions = _questions
        .map(
          (q) => ListeningAnswerSubmission(
            questionId: q.id,
            optionId: _selectedOptionsByQuestionId[q.id]!,
          ),
        )
        .toList();

    try {
      _result = await _repository.submitListeningAttempt(lessonId, submissions);
      _status = ListeningStatus.submitted;
      return true;
    } on ApiException catch (e) {
      _submitErrorMessage = e.message;
      _status = ListeningStatus.ready;
      return false;
    } catch (_) {
      _submitErrorMessage =
          'Không thể nộp bài luyện nghe lúc này. Vui lòng thử lại.';
      _status = ListeningStatus.ready;
      return false;
    } finally {
      _safeNotify();
    }
  }

  void retryAttempt() {
    if (_questions.isEmpty) return;
    _selectedOptionsByQuestionId.clear();
    _currentIndex = 0;
    _result = null;
    _submitErrorMessage = null;
    _status = ListeningStatus.ready;
    _safeNotify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
