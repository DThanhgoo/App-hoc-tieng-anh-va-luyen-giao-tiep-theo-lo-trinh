package com.englishlearning.repository;

import com.englishlearning.dto.LearningResponses.GrammarPoint;
import com.englishlearning.dto.LearningResponses.Vocabulary;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public class LearningRepository {

    private final JdbcTemplate jdbc;

    public LearningRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record UnitRow(long id, String title, int orderIndex) {}
    public record LessonRow(long id, long unitId, String title, int orderIndex, boolean completed) {}

    public boolean hasPlacementAttempt(long userId) {
        return Boolean.TRUE.equals(jdbc.queryForObject("""
                SELECT EXISTS (
                    SELECT 1 FROM quiz_attempts WHERE user_id = ? AND scope = 'PLACEMENT'
                )
                """, Boolean.class, userId));
    }

    public List<UnitRow> findUnits(long levelId) {
        return jdbc.query("""
                SELECT id, title, order_index FROM units WHERE level_id = ? ORDER BY order_index
                """, (row, index) -> new UnitRow(
                row.getLong("id"), row.getString("title"), row.getInt("order_index")
        ), levelId);
    }

    public List<LessonRow> findLessons(long levelId, long userId) {
        return jdbc.query("""
                SELECT l.id, l.unit_id, l.title, l.order_index, p.id IS NOT NULL AS completed
                FROM units u
                JOIN lessons l ON l.unit_id = u.id
                LEFT JOIN user_progress p ON p.lesson_id = l.id AND p.user_id = ?
                WHERE u.level_id = ?
                ORDER BY u.order_index, l.order_index
                """, (row, index) -> new LessonRow(
                row.getLong("id"), row.getLong("unit_id"), row.getString("title"),
                row.getInt("order_index"), row.getBoolean("completed")
        ), userId, levelId);
    }

    public Optional<Long> findLessonLevel(long lessonId) {
        return jdbc.query("""
                SELECT u.level_id FROM lessons l JOIN units u ON u.id = l.unit_id
                WHERE l.id = ?
                """, (row, index) -> row.getLong("level_id"), lessonId).stream().findFirst();
    }

    public List<Vocabulary> findVocabulary(long lessonId) {
        return jdbc.query("""
                SELECT id, word, meaning_vi, example FROM vocabularies WHERE lesson_id = ? ORDER BY id
                """, (row, index) -> new Vocabulary(
                row.getLong("id"), row.getString("word"),
                row.getString("meaning_vi"), row.getString("example")
        ), lessonId);
    }

    public List<GrammarPoint> findGrammar(long lessonId) {
        return jdbc.query("""
                SELECT id, title, explanation_vi, example FROM grammar_points WHERE lesson_id = ? ORDER BY id
                """, (row, index) -> new GrammarPoint(
                row.getLong("id"), row.getString("title"),
                row.getString("explanation_vi"), row.getString("example")
        ), lessonId);
    }

    public List<String> findQuestionScopes(long lessonId) {
        return jdbc.queryForList("SELECT DISTINCT scope FROM questions WHERE lesson_id = ?", String.class, lessonId);
    }
}
