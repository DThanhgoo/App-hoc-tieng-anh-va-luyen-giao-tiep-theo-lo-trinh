package com.englishlearning.dto;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record PatchProfileRequest(
        @Pattern(regexp = "(?s).*\\S.*", message = "Tên hiển thị không được để trống")
        @Size(max = 120, message = "Tên hiển thị tối đa 120 ký tự")
        String displayName,

        @Positive(message = "Mục tiêu học mỗi ngày phải lớn hơn 0")
        Integer dailyGoalMinutes
) {
}
