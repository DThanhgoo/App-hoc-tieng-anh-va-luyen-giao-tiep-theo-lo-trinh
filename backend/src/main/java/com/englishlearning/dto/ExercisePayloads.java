package com.englishlearning.dto;

import com.englishlearning.dto.PlacementPayloads.Answer;
import com.englishlearning.dto.PlacementPayloads.Option;
import com.fasterxml.jackson.annotation.JsonInclude;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;

public final class ExercisePayloads {
    private ExercisePayloads() {}

    public enum Scope { QUIZ, LISTENING }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    @Schema(name = "ExerciseQuestion")
    public record Question(long id, String type, String prompt, String spokenText, List<Option> options) {}

    @Schema(name = "ExerciseQuestions")
    public record Questions(List<Question> items) {}
    public record Submission(@NotEmpty @Size(max = 200) List<@NotNull @Valid Answer> answers) {}
    public record ListeningResult(long attemptId, int correctCount, int totalQuestions, int scorePercent) {}
    public record QuizResult(
            long attemptId, int correctCount, int totalQuestions, int scorePercent,
            boolean passed, boolean lessonCompleted, Long unlockedLessonId
    ) {}
}
