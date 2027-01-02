package com.englishlearning.service;

import com.englishlearning.dto.PlacementPayloads.Answer;
import com.englishlearning.dto.PlacementPayloads.AttemptRequest;
import com.englishlearning.dto.PlacementPayloads.Option;
import com.englishlearning.dto.PlacementPayloads.Question;
import com.englishlearning.dto.PlacementPayloads.Questions;
import com.englishlearning.dto.PlacementPayloads.Result;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.repository.LevelRepository;
import com.englishlearning.repository.PlacementRepository;
import com.englishlearning.repository.PlacementRepository.QuestionOption;
import com.englishlearning.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

import static com.englishlearning.dto.PlacementPayloads.QUESTION_COUNT;

@Service
@Transactional(readOnly = true)
public class PlacementService {

    private final PlacementRepository placement;
    private final UserRepository users;
    private final LevelRepository levels;

    public PlacementService(PlacementRepository placement, UserRepository users, LevelRepository levels) {
        this.placement = placement;
        this.users = users;
        this.levels = levels;
    }

    public Questions questions() {
        var items = questionBank().values().stream().map(options -> {
            var first = options.getFirst();
            return new Question(first.questionId(), first.type(), first.prompt(), options.stream()
                    .map(option -> new Option(option.optionId(), option.text())).toList());
        }).toList();
        return new Questions(items);
    }

    @Transactional
    public Result submit(String uid, AttemptRequest request, UUID retryKey) {
        long userId = userId(uid);
        String key = retryKey == null ? null : retryKey.toString();
        String answers = key == null ? null : request.answers().stream()
                .sorted(Comparator.comparing(Answer::questionId).thenComparing(Answer::optionId))
                .map(answer -> answer.questionId() + ":" + answer.optionId())
                .collect(Collectors.joining(","));
        if (key != null) {
            placement.lockUser(userId);
            var previous = placement.findRetry(userId, key);
            if (previous.isPresent()) {
                var attempt = previous.get();
                if (!answers.equals(attempt.answers())) {
                    throw new LearningAccessException(HttpStatus.CONFLICT, "PLACEMENT_RETRY_CONFLICT",
                            "Khóa gửi lại đã được dùng với bộ đáp án khác");
                }
                return attempt.result();
            }
        }
        var questions = questionBank();
        if (request.answers().size() != questions.size()) {
            throw invalidAnswers("Cần trả lời đủ 20 câu hỏi");
        }

        var seen = new HashSet<Long>();
        int correct = 0;
        for (Answer answer : request.answers()) {
            var options = questions.get(answer.questionId());
            if (options == null || !seen.add(answer.questionId())) {
                throw invalidAnswers("Câu hỏi không hợp lệ hoặc bị trùng");
            }
            var selected = options.stream().filter(option -> option.optionId() == answer.optionId())
                    .findFirst().orElseThrow(() -> invalidAnswers("Đáp án không thuộc câu hỏi đã chọn"));
            if (selected.correct()) {
                correct++;
            }
        }

        String recommended = "A1";
        if (correct >= 15) {
            recommended = "B1";
        } else if (correct >= 9) {
            recommended = "A2";
        }
        var level = levels.findByCode(recommended).orElseThrow(this::unavailable);
        long id = placement.insertAttempt(userId, level.getId(), correct, questions.size(), key, answers);
        return new Result(id, correct, questions.size(), recommended);
    }

    public Result latest(String uid) {
        return placement.findLatest(userId(uid))
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy lượt kiểm tra đầu vào"));
    }

    private long userId(String uid) {
        return users.findByFirebaseUid(uid)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng"))
                .getId();
    }

    private Map<Long, List<QuestionOption>> questionBank() {
        var questions = placement.findQuestionOptions().stream().collect(Collectors.groupingBy(
                QuestionOption::questionId, LinkedHashMap::new, Collectors.toList()
        ));
        if (questions.size() != QUESTION_COUNT || questions.values().stream().anyMatch(options ->
                options.size() < 2 || options.stream().filter(QuestionOption::correct).count() != 1)) {
            throw unavailable();
        }
        return questions;
    }

    private ProfileValidationException invalidAnswers(String message) {
        return new ProfileValidationException(Map.of("answers", message));
    }

    private LearningAccessException unavailable() {
        return new LearningAccessException(
                HttpStatus.SERVICE_UNAVAILABLE, "PLACEMENT_UNAVAILABLE", "Bài kiểm tra đầu vào chưa sẵn sàng"
        );
    }
}
