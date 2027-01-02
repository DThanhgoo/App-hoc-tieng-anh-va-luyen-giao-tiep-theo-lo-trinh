package com.englishlearning;

import com.englishlearning.repository.UserRepository;
import com.englishlearning.service.GeminiTutor;
import com.google.firebase.FirebaseApp;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.ObjectMapper;

import java.util.Map;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = "app.ai.gemini.api-key=")
@AutoConfigureMockMvc
@Transactional
@EnabledIfSystemProperty(named = "mysql.integration", matches = "true")
class SprintMySqlIntegrationTest {
    @MockitoBean private FirebaseApp firebaseApp;
    @MockitoBean private FirebaseAuth firebaseAuth;
    @MockitoSpyBean private GeminiTutor tutor;

    @Autowired private MockMvc mvc;
    @Autowired private UserRepository users;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private ObjectMapper json;

    private String owner;

    @BeforeEach
    void learners() throws Exception {
        owner = createLearner("owner-token");
        createLearner("other-token");
    }

    @Test
    void quizAndListeningRetainBestScoreAndUnlockInOrder() throws Exception {
        mvc.perform(get("/api/v1/lessons/2/quiz").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/lessons/1/quiz").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].options[0].isCorrect").doesNotExist());
        mvc.perform(get("/api/v1/lessons/1/listening").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items[0].spokenText").isNotEmpty());
        postAsOwner("/api/v1/lessons/1/listening-attempts", answers("LISTENING", true))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.scorePercent").value(100));
        assertEquals(0, progressRows());
        postAsOwner("/api/v1/lessons/1/attempts", answers("QUIZ", false))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.passed").value(false))
                .andExpect(jsonPath("$.lessonCompleted").value(false));
        assertEquals(0, progressRows());
        postAsOwner("/api/v1/lessons/1/attempts", answers("QUIZ", true))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.passed").value(true))
                .andExpect(jsonPath("$.unlockedLessonId").value(2));
        var completion = jdbc.queryForMap("""
                SELECT best_score, completed_at FROM user_progress
                WHERE user_id = (SELECT id FROM users WHERE firebase_uid = ?) AND lesson_id = 1
                """, owner);
        postAsOwner("/api/v1/lessons/1/attempts", answers("QUIZ", false))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.passed").value(false))
                .andExpect(jsonPath("$.lessonCompleted").value(true))
                .andExpect(jsonPath("$.unlockedLessonId").value(org.hamcrest.Matchers.nullValue()));
        assertEquals(100, completion.get("best_score"));
        assertEquals(completion, jdbc.queryForMap("""
                SELECT best_score, completed_at FROM user_progress
                WHERE user_id = (SELECT id FROM users WHERE firebase_uid = ?) AND lesson_id = 1
                """, owner));
        mvc.perform(get("/api/v1/lessons/2/quiz").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk());
        mvc.perform(get("/api/v1/lessons/2/quiz").header("Authorization", "Bearer other-token"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/me/progress").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.completedLessons").value(1));
    }

    @Test
    void scenariosAreLevelScopedAndCompletionIsIdempotent() throws Exception {
        mvc.perform(get("/api/v1/scenarios").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items.length()").value(1))
                .andExpect(jsonPath("$.items[0].level").value("A1"));
        mvc.perform(get("/api/v1/scenarios/1").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.steps[0].hints[0]").isNotEmpty());
        mvc.perform(get("/api/v1/scenarios/2").header("Authorization", "Bearer owner-token"))
                .andExpect(status().isForbidden());
        for (int attempt = 0; attempt < 2; attempt++) {
            postAsOwner("/api/v1/scenarios/1/complete", "{}").andExpect(status().isOk())
                    .andExpect(jsonPath("$.completed").value(true));
        }
        assertEquals(1, jdbc.queryForObject("""
                SELECT COUNT(*) FROM scenario_completions
                WHERE user_id = (SELECT id FROM users WHERE firebase_uid = ?)
                """, Integer.class, owner));
    }

    @Test
    void conversationRetriesReuseStoredPairAndEnforceOwnership() throws Exception {
        doReturn("Hello! How are you?").when(tutor).reply(eq("A1"), isNull(), anyList(), eq("Hello"));
        long id = createConversation();
        String path = "/api/v1/conversations/" + id + "/messages";
        String clientId = UUID.randomUUID().toString();
        String payload = json.writeValueAsString(Map.of("clientMessageId", clientId, "text", "Hello"));
        mvc.perform(get(path).header("Authorization", "Bearer other-token")).andExpect(status().isNotFound());
        mvc.perform(post(path).header("Authorization", "Bearer other-token").contentType("application/json")
                .content(payload)).andExpect(status().isNotFound());
        String initial = postAsOwner(path, payload).andExpect(status().isCreated())
                .andExpect(jsonPath("$.assistantMessage.text").value("Hello! How are you?"))
                .andReturn().getResponse().getContentAsString();
        String retry = postAsOwner(path, payload).andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        assertEquals(initial, retry);
        verify(tutor, times(1)).reply(eq("A1"), isNull(), anyList(), eq("Hello"));
        postAsOwner(path, json.writeValueAsString(Map.of("clientMessageId", clientId, "text", "Different")))
                .andExpect(status().isConflict());
        mvc.perform(get(path).header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items.length()").value(2));
    }

    @Test
    void missingAiConfigurationFailsWithoutPersistingMessages() throws Exception {
        long id = createConversation();
        String path = "/api/v1/conversations/" + id + "/messages";
        postAsOwner(path, json.writeValueAsString(Map.of("clientMessageId", UUID.randomUUID(), "text", "Hello")))
                .andExpect(status().isServiceUnavailable()).andExpect(jsonPath("$.code").value("AI_UNAVAILABLE"));
        mvc.perform(get(path).header("Authorization", "Bearer owner-token"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void swaggerPublishesP0PathsAndBearerScheme() throws Exception {
        mvc.perform(get("/v3/api-docs")).andExpect(status().isOk())
                .andExpect(jsonPath("$.paths['/api/v1/placement/attempts/latest'].get").exists())
                .andExpect(jsonPath("$.paths['/api/v1/lessons/{lessonId}/quiz'].get").exists())
                .andExpect(jsonPath("$.paths['/api/v1/conversations/{id}/messages'].post").exists())
                .andExpect(jsonPath("$.components.securitySchemes.firebase.scheme").value("bearer"));
        mvc.perform(get("/swagger-ui/index.html")).andExpect(status().isOk());
    }

    private String createLearner(String bearer) throws Exception {
        String uid = "sprint-" + UUID.randomUUID();
        users.upsertFromFirebase(uid, "Sprint learner", null);
        jdbc.update("UPDATE users SET current_level_id = 1 WHERE firebase_uid = ?", uid);
        var token = mock(FirebaseToken.class);
        when(token.getUid()).thenReturn(uid);
        when(firebaseAuth.verifyIdToken(bearer, true)).thenReturn(token);
        return uid;
    }

    private ResultActions postAsOwner(String path, String body) throws Exception {
        return mvc.perform(post(path).header("Authorization", "Bearer owner-token")
                .contentType("application/json").content(body));
    }

    private long createConversation() throws Exception {
        var response = postAsOwner("/api/v1/conversations", "{}").andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return json.readTree(response).path("id").asLong();
    }

    private int progressRows() {
        return jdbc.queryForObject("""
                SELECT COUNT(*) FROM user_progress WHERE user_id = (SELECT id FROM users WHERE firebase_uid = ?)
                """, Integer.class, owner);
    }

    private String answers(String scope, boolean correct) {
        var rows = jdbc.queryForList("""
                SELECT q.id AS questionId, MIN(o.id) AS optionId
                FROM questions q JOIN question_options o ON o.question_id = q.id
                WHERE q.lesson_id = 1 AND q.scope = ? AND o.is_correct = ?
                GROUP BY q.id ORDER BY q.id
                """, scope, correct);
        return json.writeValueAsString(Map.of("answers", rows, "scorePercent", 100));
    }
}
