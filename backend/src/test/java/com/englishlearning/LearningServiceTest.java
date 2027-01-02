package com.englishlearning;

import com.englishlearning.dto.LearningProfileRequest;
import com.englishlearning.dto.LearningResponses.LessonStatus;
import com.englishlearning.dto.LearningResponses.Progress;
import com.englishlearning.entity.Level;
import com.englishlearning.entity.User;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.repository.LearningRepository;
import com.englishlearning.repository.LearningRepository.LessonRow;
import com.englishlearning.repository.LearningRepository.UnitRow;
import com.englishlearning.repository.LevelRepository;
import com.englishlearning.repository.UserRepository;
import com.englishlearning.service.LearningService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class LearningServiceTest {

    private final UserRepository users = mock(UserRepository.class);
    private final LevelRepository levels = mock(LevelRepository.class);
    private final LearningRepository learning = mock(LearningRepository.class);
    private final LearningService service = new LearningService(users, levels, learning);
    private final User user = mock(User.class);
    private final Level level = mock(Level.class);

    @BeforeEach
    void setUp() {
        when(users.findByFirebaseUid("uid")).thenReturn(Optional.of(user));
        when(user.getId()).thenReturn(7L);
        when(user.getCurrentLevel()).thenReturn(level);
        when(level.getId()).thenReturn(1L);
        when(level.getCode()).thenReturn("A1");
    }

    @Test
    void selfSelectionUpdatesLevelAndGoal() {
        when(levels.findByCode("A1")).thenReturn(Optional.of(level));
        service.updateProfile("uid", new LearningProfileRequest(
                LearningProfileRequest.LevelCode.A1, LearningProfileRequest.Source.SELF_SELECTED, 15
        ));
        verify(user).selectLevel(level);
        verify(user).updateProfile(null, 15);
    }

    @Test
    void placementRequiresAnAttemptForTheAuthenticatedUser() {
        assertThrows(ProfileValidationException.class, () -> service.updateProfile("uid",
                new LearningProfileRequest(
                        LearningProfileRequest.LevelCode.A1, LearningProfileRequest.Source.PLACEMENT, 15
                )));
        verify(learning).hasPlacementAttempt(7L);
    }

    @Test
    void newLearnerCanOpenOnlyTheFirstLesson() {
        when(learning.findUnits(1L)).thenReturn(List.of(new UnitRow(10L, "Introductions", 1)));
        when(learning.findLessons(1L, 7L)).thenReturn(List.of(
                new LessonRow(11L, 10L, "Hello", 1, false),
                new LessonRow(12L, 10L, "About me", 2, false)
        ));
        when(learning.findLessonLevel(11L)).thenReturn(Optional.of(1L));
        when(learning.findLessonLevel(12L)).thenReturn(Optional.of(1L));
        when(learning.findLessonLevel(20L)).thenReturn(Optional.of(2L));
        when(learning.findQuestionScopes(11L)).thenReturn(List.of("QUIZ"));

        var lessons = service.roadmap("uid").units().getFirst().lessons();
        assertEquals(List.of(LessonStatus.AVAILABLE, LessonStatus.LOCKED),
                lessons.stream().map(lesson -> lesson.status()).toList());
        assertEquals(new Progress("A1", 0, 2, 0), service.progress("uid"));
        assertTrue(service.lesson("uid", 11L).hasQuiz());
        assertEquals("LESSON_LOCKED",
                assertThrows(LearningAccessException.class, () -> service.lesson("uid", 12L)).getCode());
        assertEquals("LESSON_LOCKED",
                assertThrows(LearningAccessException.class, () -> service.lesson("uid", 20L)).getCode());
    }

    @Test
    void completedLessonCountsTowardProgressAndOpensNextUnit() {
        when(learning.findUnits(1L)).thenReturn(List.of(
                new UnitRow(10L, "Introductions", 1),
                new UnitRow(20L, "Daily life", 2)
        ));
        when(learning.findLessons(1L, 7L)).thenReturn(List.of(
                new LessonRow(11L, 10L, "Hello", 1, true),
                new LessonRow(21L, 20L, "About my day", 1, false)
        ));
        var units = service.roadmap("uid").units();
        assertEquals(LessonStatus.COMPLETED, units.getFirst().lessons().getFirst().status());
        assertEquals(LessonStatus.AVAILABLE, units.getLast().lessons().getFirst().status());
        assertEquals(new Progress("A1", 1, 2, 50), service.progress("uid"));
    }

    @Test
    void roadmapRequiresASelectedLevel() {
        when(user.getCurrentLevel()).thenReturn(null);
        assertEquals("LEVEL_REQUIRED",
                assertThrows(LearningAccessException.class, () -> service.roadmap("uid")).getCode());
    }
}
