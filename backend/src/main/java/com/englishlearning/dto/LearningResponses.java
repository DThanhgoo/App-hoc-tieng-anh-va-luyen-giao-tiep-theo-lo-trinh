package com.englishlearning.dto;

import java.util.List;

public final class LearningResponses {

    private LearningResponses() {
    }

    public enum LessonStatus { COMPLETED, AVAILABLE, LOCKED }

    public record Roadmap(String level, List<Unit> units) {}
    public record Unit(long id, String title, int orderIndex, List<Lesson> lessons) {}
    public record Lesson(long id, String title, int orderIndex, LessonStatus status) {}
    public record Progress(String level, int completedLessons, int totalLessons, int completionPercent) {}
    public record Vocabulary(long id, String word, String meaningVi, String example) {}
    public record GrammarPoint(long id, String title, String explanationVi, String example) {}
    public record LessonDetail(
            long id, String title, String level, long unitId,
            List<Vocabulary> vocabularies, List<GrammarPoint> grammarPoints,
            boolean hasListening, boolean hasQuiz
    ) {}
}
