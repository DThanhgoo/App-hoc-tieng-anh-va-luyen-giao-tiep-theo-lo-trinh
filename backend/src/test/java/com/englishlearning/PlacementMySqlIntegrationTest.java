package com.englishlearning;

import com.englishlearning.dto.PlacementPayloads.Answer;
import com.englishlearning.dto.PlacementPayloads.AttemptRequest;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.repository.PlacementRepository;
import com.englishlearning.repository.UserRepository;
import com.englishlearning.service.PlacementService;
import com.google.firebase.FirebaseApp;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.annotation.Propagation;

import java.util.ArrayList;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
@EnabledIfSystemProperty(named = "mysql.integration", matches = "true")
class PlacementMySqlIntegrationTest {

    @MockitoBean
    private FirebaseApp firebaseApp;

    @MockitoBean
    private FirebaseAuth firebaseAuth;

    @Autowired
    private MockMvc mvc;

    @Autowired
    private UserRepository users;

    @Autowired
    private PlacementRepository questions;

    @Autowired
    private PlacementService placement;

    @Autowired
    private JdbcTemplate jdbc;

    @Autowired
    private EntityManager entityManager;

    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void concurrentRetriesReturnOnePersistedAttempt() throws Exception {
        String uid = "be05-retry-" + UUID.randomUUID();
        jdbc.update("INSERT INTO users (firebase_uid, display_name) VALUES (?, 'Retry learner')", uid);
        long userId = jdbc.queryForObject("SELECT id FROM users WHERE firebase_uid = ?", Long.class, uid);
        var answers = questions.findQuestionOptions().stream()
                .filter(PlacementRepository.QuestionOption::correct)
                .map(option -> new Answer(option.questionId(), option.optionId())).toList();
        var request = new AttemptRequest(answers);
        UUID key = UUID.randomUUID();
        var start = new CountDownLatch(1);
        var executor = Executors.newFixedThreadPool(2);
        try {
            var first = executor.submit(() -> {
                start.await();
                return placement.submit(uid, request, key);
            });
            var second = executor.submit(() -> {
                start.await();
                return placement.submit(uid, request, key);
            });
            start.countDown();
            var result = first.get(20, TimeUnit.SECONDS);
            assertEquals(result, second.get(20, TimeUnit.SECONDS));
            assertEquals(1, jdbc.queryForObject(
                    "SELECT COUNT(*) FROM quiz_attempts WHERE user_id = ?", Integer.class, userId));
            assertEquals(result, placement.latest(uid));
        } finally {
            executor.shutdownNow();
            executor.awaitTermination(20, TimeUnit.SECONDS);
            jdbc.update("DELETE FROM quiz_attempts WHERE user_id = ?", userId);
            jdbc.update("DELETE FROM users WHERE id = ? AND firebase_uid = ?", userId, uid);
        }
    }

    @Test
    void placementHttpFlowPersistsAttemptAndReturnsStringForMissingEmail() throws Exception {
        String uid = "be05-" + UUID.randomUUID();
        String key = UUID.randomUUID().toString();
        var token = mock(FirebaseToken.class);
        when(token.getUid()).thenReturn(uid);
        when(firebaseAuth.verifyIdToken("placement-test-token", true)).thenReturn(token);

        mvc.perform(get("/api/v1/placement/questions")).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/v1/me/sync").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.email").value(""));
        mvc.perform(get("/api/v1/placement/attempts/latest")
                        .header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isNotFound());
        mvc.perform(get("/api/v1/placement/questions").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items.length()").value(20))
                .andExpect(jsonPath("$.items[*].options[*].correct").isEmpty())
                .andExpect(jsonPath("$.items[*].options[*].isCorrect").isEmpty());

        String answers = questions.findQuestionOptions().stream()
                .filter(PlacementRepository.QuestionOption::correct)
                .map(option -> """
                        {"questionId":%d,"optionId":%d}
                        """.formatted(option.questionId(), option.optionId()).strip())
                .collect(Collectors.joining(",", "[", "]"));
        var submitted = mvc.perform(post("/api/v1/placement/attempts")
                        .header("Authorization", "Bearer placement-test-token").header("Idempotency-Key", key)
                        .contentType("application/json")
                        .content("{\"answers\":" + answers + ",\"correctCount\":0}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.attemptId").isNumber())
                .andExpect(jsonPath("$.correctCount").value(20))
                .andExpect(jsonPath("$.totalQuestions").value(20))
                .andExpect(jsonPath("$.recommendedLevel").value("B1"))
                .andReturn().getResponse().getContentAsString();
        String replay = mvc.perform(post("/api/v1/placement/attempts")
                        .header("Authorization", "Bearer placement-test-token").header("Idempotency-Key", key)
                        .contentType("application/json").content("{\"answers\":" + answers + "}"))
                .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        assertEquals(submitted, replay);
        mvc.perform(post("/api/v1/placement/attempts")
                        .header("Authorization", "Bearer placement-test-token").header("Idempotency-Key", key)
                        .contentType("application/json")
                        .content("""
                                {"answers":[{"questionId":1,"optionId":1}]}
                                """))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("PLACEMENT_RETRY_CONFLICT"));
        mvc.perform(post("/api/v1/placement/attempts")
                        .header("Authorization", "Bearer placement-test-token")
                        .header("Idempotency-Key", "invalid")
                        .contentType("application/json").content("{\"answers\":" + answers + "}"))
                .andExpect(status().isBadRequest());
        String latest = mvc.perform(get("/api/v1/placement/attempts/latest")
                        .header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        assertEquals(submitted, latest);
        var otherToken = mock(FirebaseToken.class);
        String otherUid = "be05-" + UUID.randomUUID();
        when(otherToken.getUid()).thenReturn(otherUid);
        when(firebaseAuth.verifyIdToken("other-placement-token", true)).thenReturn(otherToken);
        users.upsertFromFirebase(otherUid, "Other learner", null);
        mvc.perform(get("/api/v1/placement/attempts/latest")
                        .header("Authorization", "Bearer other-placement-token"))
                .andExpect(status().isNotFound());
        mvc.perform(post("/api/v1/placement/attempts")
                        .header("Authorization", "Bearer other-placement-token")
                        .contentType("application/json").content("{\"answers\":" + answers + "}"))
                .andExpect(status().isCreated());
        mvc.perform(get("/api/v1/me").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.level").value(org.hamcrest.Matchers.nullValue()))
                .andExpect(jsonPath("$.email").value(""));
        mvc.perform(put("/api/v1/me/learning-profile").header("Authorization", "Bearer placement-test-token")
                        .contentType("application/json")
                        .content("""
                                {"level":"B1","source":"PLACEMENT","dailyGoalMinutes":15}
                                """))
                .andExpect(status().isOk()).andExpect(jsonPath("$.level").value("B1"))
                .andExpect(jsonPath("$.email").value(""));
        entityManager.flush();
        entityManager.clear();
        mvc.perform(get("/api/v1/me").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.level").value("B1"))
                .andExpect(jsonPath("$.email").value(""));
        mvc.perform(get("/api/v1/roadmap").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.level").value("B1"))
                .andExpect(jsonPath("$.units[0].lessons[0].status").value("AVAILABLE"))
                .andExpect(jsonPath("$.units[0].lessons[1].status").value("LOCKED"));
        mvc.perform(get("/api/v1/me/progress").header("Authorization", "Bearer placement-test-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.level").value("B1"))
                .andExpect(jsonPath("$.completedLessons").value(0))
                .andExpect(jsonPath("$.totalLessons").value(2))
                .andExpect(jsonPath("$.completionPercent").value(0));
        assertEquals("B1", jdbc.queryForObject("""
                SELECT l.code FROM quiz_attempts a
                JOIN users u ON u.id = a.user_id JOIN levels l ON l.id = a.recommended_level
                WHERE u.firebase_uid = ? AND a.scope = 'PLACEMENT'
                  AND a.correct_count = 20 AND a.total_questions = 20 AND a.score_percent = 100
                """, String.class, uid));
    }

    @Test
    void gradingChecksThresholdsAndRejectsDuplicateOrMismatchedAnswers() {
        String uid = "be05-" + UUID.randomUUID();
        users.upsertFromFirebase(uid, "Placement learner", null);
        var bank = questions.findQuestionOptions().stream()
                .collect(Collectors.groupingBy(PlacementRepository.QuestionOption::questionId))
                .entrySet().stream().toList();
        for (int correct : new int[]{8, 9, 14, 15}) {
            var answers = new ArrayList<Answer>();
            for (int index = 0; index < bank.size(); index++) {
                var question = bank.get(index);
                boolean expectedCorrect = index < correct;
                var option = question.getValue().stream().filter(row -> row.correct() == expectedCorrect)
                        .findFirst().orElseThrow();
                answers.add(new Answer(question.getKey(), option.optionId()));
            }
            var result = placement.submit(uid, new AttemptRequest(answers), UUID.randomUUID());
            assertEquals(correct, result.correctCount());
            assertEquals(correct == 8 ? "A1" : correct == 15 ? "B1" : "A2", result.recommendedLevel());
            assertTrue(result.attemptId() > 0);
        }

        var answers = new ArrayList<>(bank.stream().map(question ->
                new Answer(question.getKey(), question.getValue().getFirst().optionId())).toList());
        var invalid = new ArrayList<>(answers);
        invalid.set(1, answers.getFirst());
        assertThrows(ProfileValidationException.class,
                () -> placement.submit(uid, new AttemptRequest(invalid), UUID.randomUUID()));
        invalid.set(1, new Answer(answers.get(1).questionId(), answers.getFirst().optionId()));
        assertThrows(ProfileValidationException.class,
                () -> placement.submit(uid, new AttemptRequest(invalid), UUID.randomUUID()));
    }
}
