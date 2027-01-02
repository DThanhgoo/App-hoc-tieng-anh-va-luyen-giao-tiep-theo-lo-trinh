package com.englishlearning.service;

import com.englishlearning.dto.ExercisePayloads.ListeningResult;
import com.englishlearning.dto.ExercisePayloads.Question;
import com.englishlearning.dto.ExercisePayloads.Questions;
import com.englishlearning.dto.ExercisePayloads.QuizResult;
import com.englishlearning.dto.ExercisePayloads.Scope;
import com.englishlearning.dto.ExercisePayloads.Submission;
import com.englishlearning.dto.LearningResponses.LessonStatus;
import com.englishlearning.dto.PlacementPayloads.Option;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.repository.ExerciseRepository;
import com.englishlearning.repository.ExerciseRepository.Choice;
import com.englishlearning.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class ExerciseService {
    private final LearningService learning;
    private final ExerciseRepository exercises;
    private final UserRepository users;

    public ExerciseService(LearningService learning, ExerciseRepository exercises, UserRepository users) {
        this.learning = learning;
        this.exercises = exercises;
        this.users = users;
    }

    public Questions questions(String uid, long lessonId, Scope scope) {
        learning.lesson(uid, lessonId);
        return new Questions(bank(lessonId, scope).values().stream().map(choices -> {
            var first = choices.getFirst();
            return new Question(first.questionId(), first.type(), first.prompt(),
                    scope == Scope.LISTENING ? first.spokenText() : null,
                    choices.stream().map(choice -> new Option(choice.optionId(), choice.text())).toList());
        }).toList());
    }

    @Transactional
    public QuizResult submitQuiz(String uid, long lessonId, Submission submission) {
        exercises.lockLearner(uid);
        var lessons = learning.roadmap(uid).units().stream().flatMap(unit -> unit.lessons().stream()).toList();
        learning.lesson(uid, lessonId);
        var evaluated = evaluate(uid, lessonId, Scope.QUIZ, submission);
        boolean passed = evaluated.scorePercent() >= 70;
        boolean alreadyCompleted = lessons.stream().anyMatch(lesson ->
                lesson.id() == lessonId && lesson.status() == LessonStatus.COMPLETED);
        Long unlocked = null;
        if (passed) {
            exercises.completeLesson(evaluated.userId(), lessonId, evaluated.scorePercent());
            if (!alreadyCompleted) {
                for (int i = 0; i + 1 < lessons.size(); i++) {
                    if (lessons.get(i).id() == lessonId
                            && lessons.get(i + 1).status() == LessonStatus.LOCKED) {
                        unlocked = lessons.get(i + 1).id();
                        break;
                    }
                }
            }
        }
        return new QuizResult(evaluated.id(), evaluated.correct(), evaluated.total(), evaluated.scorePercent(),
                passed, passed || alreadyCompleted, unlocked);
    }

    @Transactional
    public ListeningResult submitListening(String uid, long lessonId, Submission submission) {
        learning.lesson(uid, lessonId);
        var evaluated = evaluate(uid, lessonId, Scope.LISTENING, submission);
        return new ListeningResult(evaluated.id(), evaluated.correct(), evaluated.total(), evaluated.scorePercent());
    }

    private record Evaluated(long userId, long id, int correct, int total, int scorePercent) {}

    private Evaluated evaluate(String uid, long lessonId, Scope scope, Submission submission) {
        var questions = bank(lessonId, scope);
        if (submission.answers().size() != questions.size()) {
            throw invalid("Cần trả lời đủ các câu hỏi");
        }
        var seen = new HashSet<Long>();
        int correct = 0;
        for (var answer : submission.answers()) {
            var choices = questions.get(answer.questionId());
            if (choices == null || !seen.add(answer.questionId())) {
                throw invalid("Câu hỏi không hợp lệ hoặc bị trùng");
            }
            var choice = choices.stream().filter(item -> item.optionId() == answer.optionId()).findFirst()
                    .orElseThrow(() -> invalid("Đáp án không thuộc câu hỏi đã chọn"));
            if (choice.correct()) {
                correct++;
            }
        }
        long userId = users.findByFirebaseUid(uid).orElseThrow().getId();
        int score = correct * 100 / questions.size();
        long id = exercises.insertAttempt(userId, lessonId, scope, correct, questions.size(), score);
        return new Evaluated(userId, id, correct, questions.size(), score);
    }

    private Map<Long, List<Choice>> bank(long lessonId, Scope scope) {
        var questions = exercises.choices(lessonId, scope).stream().collect(Collectors.groupingBy(
                Choice::questionId, LinkedHashMap::new, Collectors.toList()));
        if (questions.isEmpty()) {
            throw new ResourceNotFoundException("Không tìm thấy bài tập");
        }
        if (questions.values().stream().anyMatch(choices -> choices.size() < 2
                || choices.stream().filter(Choice::correct).count() != 1
                || (scope == Scope.LISTENING && (choices.getFirst().spokenText() == null
                || choices.getFirst().spokenText().isBlank())))) {
            throw new LearningAccessException(HttpStatus.SERVICE_UNAVAILABLE, "EXERCISE_UNAVAILABLE",
                    "Bài tập chưa sẵn sàng");
        }
        return questions;
    }

    private ProfileValidationException invalid(String message) {
        return new ProfileValidationException(Map.of("answers", message));
    }
}
