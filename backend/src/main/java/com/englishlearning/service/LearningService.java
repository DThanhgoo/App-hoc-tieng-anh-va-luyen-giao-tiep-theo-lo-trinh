package com.englishlearning.service;

import com.englishlearning.dto.LearningProfileRequest;
import com.englishlearning.dto.LearningResponses.Lesson;
import com.englishlearning.dto.LearningResponses.LessonDetail;
import com.englishlearning.dto.LearningResponses.LessonStatus;
import com.englishlearning.dto.LearningResponses.Progress;
import com.englishlearning.dto.LearningResponses.Roadmap;
import com.englishlearning.dto.LearningResponses.Unit;
import com.englishlearning.dto.UserProfileResponse;
import com.englishlearning.entity.Level;
import com.englishlearning.entity.User;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.repository.LearningRepository;
import com.englishlearning.repository.LearningRepository.LessonRow;
import com.englishlearning.repository.LevelRepository;
import com.englishlearning.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Transactional(readOnly = true)
public class LearningService {

    private final UserRepository users;
    private final LevelRepository levels;
    private final LearningRepository learning;

    public LearningService(UserRepository users, LevelRepository levels, LearningRepository learning) {
        this.users = users;
        this.levels = levels;
        this.learning = learning;
    }

    @Transactional
    public UserProfileResponse updateProfile(String uid, LearningProfileRequest request) {
        User user = findUser(uid);
        if (request.source() == LearningProfileRequest.Source.PLACEMENT
                && !learning.hasPlacementAttempt(user.getId())) {
            throw new ProfileValidationException(Map.of("source", "Cần hoàn thành kiểm tra đầu vào"));
        }
        Level level = levels.findByCode(request.level().name())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy trình độ"));
        user.selectLevel(level);
        user.updateProfile(null, request.dailyGoalMinutes());
        return UserProfileResponse.from(user);
    }

    public Roadmap roadmap(String uid) {
        User user = findUser(uid);
        Level level = requireLevel(user);
        List<LessonRow> rows = learning.findLessons(level.getId(), user.getId());
        Long availableId = firstIncomplete(rows);
        var byUnit = rows.stream().collect(Collectors.groupingBy(LessonRow::unitId));
        List<Unit> units = learning.findUnits(level.getId()).stream()
                .map(unit -> new Unit(unit.id(), unit.title(), unit.orderIndex(),
                        byUnit.getOrDefault(unit.id(), List.of()).stream()
                                .map(row -> new Lesson(row.id(), row.title(), row.orderIndex(), status(row, availableId)))
                                .toList()))
                .toList();
        return new Roadmap(level.getCode(), units);
    }

    public Progress progress(String uid) {
        User user = findUser(uid);
        Level level = requireLevel(user);
        List<LessonRow> lessons = learning.findLessons(level.getId(), user.getId());
        int completed = (int) lessons.stream().filter(LessonRow::completed).count();
        int total = lessons.size();
        return new Progress(level.getCode(), completed, total,
                total == 0 ? 0 : (int) Math.round(100.0 * completed / total));
    }

    public LessonDetail lesson(String uid, long lessonId) {
        User user = findUser(uid);
        Level level = requireLevel(user);
        long lessonLevel = learning.findLessonLevel(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học"));
        if (lessonLevel != level.getId()) {
            throw locked();
        }
        List<LessonRow> rows = learning.findLessons(level.getId(), user.getId());
        LessonRow row = rows.stream().filter(item -> item.id() == lessonId).findFirst()
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học"));
        if (status(row, firstIncomplete(rows)) == LessonStatus.LOCKED) {
            throw locked();
        }
        List<String> scopes = learning.findQuestionScopes(lessonId);
        return new LessonDetail(row.id(), row.title(), level.getCode(), row.unitId(),
                learning.findVocabulary(lessonId), learning.findGrammar(lessonId),
                scopes.contains("LISTENING"), scopes.contains("QUIZ"));
    }

    private User findUser(String uid) {
        return users.findByFirebaseUid(uid)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng"));
    }

    private Level requireLevel(User user) {
        Level level = user.getCurrentLevel();
        if (level == null) {
            throw new LearningAccessException(HttpStatus.CONFLICT, "LEVEL_REQUIRED", "Cần chọn trình độ trước");
        }
        return level;
    }

    private Long firstIncomplete(List<LessonRow> rows) {
        return rows.stream().filter(row -> !row.completed()).map(LessonRow::id).findFirst().orElse(null);
    }

    private LessonStatus status(LessonRow row, Long availableId) {
        if (row.completed()) {
            return LessonStatus.COMPLETED;
        }
        return availableId != null && row.id() == availableId ? LessonStatus.AVAILABLE : LessonStatus.LOCKED;
    }

    private LearningAccessException locked() {
        return new LearningAccessException(HttpStatus.FORBIDDEN, "LESSON_LOCKED", "Bài học chưa được mở");
    }
}
