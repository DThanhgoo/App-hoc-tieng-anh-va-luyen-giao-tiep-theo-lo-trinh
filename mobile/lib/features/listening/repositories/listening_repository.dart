import '../models/listening_models.dart';

abstract class ListeningRepository {
  Future<List<ListeningQuestion>> getListeningQuestions(int lessonId);

  Future<ListeningResult> submitListeningAttempt(
    int lessonId,
    List<ListeningAnswerSubmission> answers,
  );
}
