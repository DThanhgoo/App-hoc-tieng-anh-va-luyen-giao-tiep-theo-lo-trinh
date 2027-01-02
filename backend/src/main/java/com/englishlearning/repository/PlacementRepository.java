package com.englishlearning.repository;

import com.englishlearning.dto.PlacementPayloads.Result;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.Statement;
import java.util.List;
import java.util.Optional;

@Repository
public class PlacementRepository {

    private final JdbcTemplate jdbc;

    public PlacementRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record QuestionOption(
            long questionId, String type, String prompt, long optionId, String text, boolean correct
    ) {}

    public record SavedAttempt(Result result, String answers) {}

    public void lockUser(long userId) {
        jdbc.queryForObject("SELECT id FROM users WHERE id = ? FOR UPDATE", Long.class, userId);
    }

    public Optional<SavedAttempt> findRetry(long userId, String retryKey) {
        return jdbc.query("""
                SELECT a.id, a.correct_count, a.total_questions, l.code, a.placement_answers
                FROM quiz_attempts a JOIN levels l ON l.id = a.recommended_level
                WHERE a.user_id = ? AND a.scope = 'PLACEMENT' AND a.placement_retry_key = ?
                FOR UPDATE
                """, (row, index) -> new SavedAttempt(new Result(
                row.getLong("id"), row.getInt("correct_count"), row.getInt("total_questions"),
                row.getString("code")
        ), row.getString("placement_answers")), userId, retryKey).stream().findFirst();
    }

    public Optional<Result> findLatest(long userId) {
        return jdbc.query("""
                SELECT a.id, a.correct_count, a.total_questions, l.code
                FROM quiz_attempts a JOIN levels l ON l.id = a.recommended_level
                WHERE a.user_id = ? AND a.scope = 'PLACEMENT'
                ORDER BY a.created_at DESC, a.id DESC LIMIT 1
                """, (row, index) -> new Result(
                row.getLong("id"), row.getInt("correct_count"), row.getInt("total_questions"),
                row.getString("code")
        ), userId).stream().findFirst();
    }

    public List<QuestionOption> findQuestionOptions() {
        return jdbc.query("""
                SELECT q.id AS question_id, q.type, q.prompt, o.id AS option_id, o.text, o.is_correct
                FROM questions q JOIN question_options o ON o.question_id = q.id
                WHERE q.scope = 'PLACEMENT' AND q.lesson_id IS NULL
                ORDER BY q.order_index, q.id, o.order_index
                """, (row, index) -> new QuestionOption(
                row.getLong("question_id"), row.getString("type"), row.getString("prompt"),
                row.getLong("option_id"), row.getString("text"), row.getBoolean("is_correct")
        ));
    }

    public long insertAttempt(
            long userId, long recommendedLevelId, int correct, int total, String retryKey, String answers
    ) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO quiz_attempts
                        (user_id, scope, correct_count, total_questions, score_percent, recommended_level,
                         placement_retry_key, placement_answers)
                    VALUES (?, 'PLACEMENT', ?, ?, ?, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, userId);
            statement.setInt(2, correct);
            statement.setInt(3, total);
            statement.setInt(4, (int) Math.round(100.0 * correct / total));
            statement.setLong(5, recommendedLevelId);
            statement.setString(6, retryKey);
            statement.setString(7, answers);
            return statement;
        }, keys);
        Number key = keys.getKey();
        if (key == null) {
            throw new IllegalStateException("Placement insert did not return an attempt ID");
        }
        return key.longValue();
    }
}
