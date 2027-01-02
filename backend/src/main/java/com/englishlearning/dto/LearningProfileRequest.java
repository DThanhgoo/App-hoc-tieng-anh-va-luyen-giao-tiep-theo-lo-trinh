package com.englishlearning.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

public record LearningProfileRequest(
        @NotNull LevelCode level,
        @NotNull Source source,
        @NotNull @Positive Integer dailyGoalMinutes
) {
    public enum LevelCode { A1, A2, B1 }
    public enum Source { SELF_SELECTED, PLACEMENT }
}
