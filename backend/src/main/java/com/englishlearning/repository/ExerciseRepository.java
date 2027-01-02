package com.englishlearning.repository;

import com.englishlearning.dto.ExercisePayloads.Scope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;

import java.sql.Statement;
import java.util.List;

@Repository
public class ExerciseRepository {
    private final JdbcTemplate jdbc;

    public ExerciseRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record Choice(long questionId, String type, String prompt, String spokenText,
                         long optionId, String text, boolean correct) {}

    public List<Choice> choices(long lessonId, Scope scope) {
        return jdbc.query("""
                SELECT q.id, q.type, q.prompt, q.spoken_text, o.id AS option_id, o.text, o.is_correct
                FROM questions q LEFT JOIN question_options o ON o.question_id = q.id
                WHERE q.lesson_id = ? AND q.scope = ?
                ORDER BY q.order_index, q.id, o.order_index
                """, (row, index) -> new Choice(row.getLong("id"), row.getString("type"),
                row.getString("prompt"), row.getString("spoken_text"), row.getLong("option_id"),
                row.getString("text"), row.getBoolean("is_correct")), lessonId, scope.name());
    }

    public void lockLearner(String uid) {
        jdbc.query("SELECT id FROM users WHERE firebase_uid = ? FOR UPDATE", (row, index) -> row.getLong(1), uid);
    }

    public long insertAttempt(long userId, long lessonId, Scope scope, int correct, int total, int score) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO quiz_attempts
                        (user_id, lesson_id, scope, correct_count, total_questions, score_percent)
                    VALUES (?, ?, ?, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, userId);
            statement.setLong(2, lessonId);
            statement.setString(3, scope.name());
            statement.setInt(4, correct);
            statement.setInt(5, total);
            statement.setInt(6, score);
            return statement;
        }, keys);
        return keys.getKey().longValue();
    }

    public void completeLesson(long userId, long lessonId, int score) {
        jdbc.update("""
                INSERT INTO user_progress (user_id, lesson_id, completed_at, best_score)
                VALUES (?, ?, CURRENT_TIMESTAMP, ?)
                ON DUPLICATE KEY UPDATE best_score = GREATEST(best_score, ?)
                """, userId, lessonId, score, score);
    }
}
