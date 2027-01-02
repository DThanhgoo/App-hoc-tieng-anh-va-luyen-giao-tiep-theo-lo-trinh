package com.englishlearning.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import java.util.List;

public final class PlacementPayloads {

    private PlacementPayloads() {
    }

    public static final int QUESTION_COUNT = 20;

    public record Option(long id, String text) {}
    @Schema(name = "PlacementQuestion")
    public record Question(long id, String type, String prompt, List<Option> options) {}

    @Schema(name = "PlacementQuestions")
    public record Questions(List<Question> items) {}

    public record Answer(@NotNull @Positive Long questionId, @NotNull @Positive Long optionId) {}

    public record AttemptRequest(
            @NotEmpty @Size(max = QUESTION_COUNT) List<@NotNull @Valid Answer> answers
    ) {}

    public record Result(long attemptId, int correctCount, int totalQuestions, String recommendedLevel) {}
}
