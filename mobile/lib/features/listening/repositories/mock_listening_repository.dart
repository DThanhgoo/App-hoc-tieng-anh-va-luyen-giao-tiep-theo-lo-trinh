import '../../../core/network/api_exception.dart';
import '../models/listening_models.dart';
import 'listening_repository.dart';

/// Explicit dev/test mock repository for CV-07.
///
/// Only activated via explicit dev flag (`USE_MOCK_CONVERSATION=true`) or tests.
class MockListeningRepository implements ListeningRepository {
  final List<ListeningQuestion> _questions;
  final Map<int, int> _correctOptionIds;
  final ApiException? loadError;
  final ApiException? submitError;
  int _attemptCounter = 1;

  MockListeningRepository({
    List<ListeningQuestion>? questions,
    Map<int, int>? correctOptionIds,
    this.loadError,
    this.submitError,
  }) : _questions = questions ?? _defaultQuestions,
       _correctOptionIds = correctOptionIds ?? _defaultCorrectOptionIds;

  @override
  Future<List<ListeningQuestion>> getListeningQuestions(int lessonId) async {
    if (loadError != null) {
      throw loadError!;
    }
    return _questions;
  }

  @override
  Future<ListeningResult> submitListeningAttempt(
    int lessonId,
    List<ListeningAnswerSubmission> answers,
  ) async {
    if (submitError != null) {
      throw submitError!;
    }

    final total = _questions.length;
    var correct = 0;
    for (final answer in answers) {
      if (_correctOptionIds[answer.questionId] == answer.optionId) {
        correct++;
      }
    }
    final scorePercent = total == 0 ? 0 : ((correct * 100) / total).round();

    return ListeningResult(
      attemptId: _attemptCounter++,
      correctCount: correct,
      totalQuestions: total,
      scorePercent: scorePercent,
    );
  }

  static const List<ListeningQuestion> _defaultQuestions = [
    ListeningQuestion(
      id: 501,
      type: 'SINGLE_CHOICE',
      prompt: 'What does the customer order?',
      spokenText: 'Good morning! Could I have an iced latte and a chocolate croissant, please?',
      options: [
        ListeningOption(id: 5001, text: 'A hot green tea and a sandwich'),
        ListeningOption(
          id: 5002,
          text: 'An iced latte and a chocolate croissant',
        ),
        ListeningOption(id: 5003, text: 'An espresso and a blueberry muffin'),
        ListeningOption(id: 5004, text: 'Orange juice and a plain bagel'),
      ],
    ),
    ListeningQuestion(
      id: 502,
      type: 'SINGLE_CHOICE',
      prompt: 'Where is the train station?',
      spokenText: 'Go straight ahead for two blocks, then turn left. The train station is right next to the city library.',
      options: [
        ListeningOption(id: 5005, text: 'Across from the hospital'),
        ListeningOption(id: 5006, text: 'Behind the supermarket'),
        ListeningOption(id: 5007, text: 'Next to the city library'),
        ListeningOption(id: 5008, text: 'Inside the shopping mall'),
      ],
    ),
    ListeningQuestion(
      id: 503,
      type: 'SINGLE_CHOICE',
      prompt: 'What time does the English class start?',
      spokenText: 'Please arrive by eight fifteen. Our English class starts promptly at eight thirty.',
      options: [
        ListeningOption(id: 5009, text: '8:00 AM'),
        ListeningOption(id: 5010, text: '8:15 AM'),
        ListeningOption(id: 5011, text: '8:30 AM'),
        ListeningOption(id: 5012, text: '9:00 AM'),
      ],
    ),
  ];

  static const Map<int, int> _defaultCorrectOptionIds = {
    501: 5002,
    502: 5007,
    503: 5011,
  };
}
