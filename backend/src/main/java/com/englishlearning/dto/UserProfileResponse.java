package com.englishlearning.dto;

import com.englishlearning.entity.User;

public record UserProfileResponse(
        Long id,
        String displayName,
        String email,
        String level,
        Integer dailyGoalMinutes
) {

    public UserProfileResponse {
        email = email == null ? "" : email;
    }

    public static UserProfileResponse from(User user) {
        return new UserProfileResponse(
                user.getId(),
                user.getDisplayName(),
                user.getEmail(),
                user.getCurrentLevel() == null
                        ? null
                        : user.getCurrentLevel().getCode(),
                user.getDailyGoalMinutes()
        );
    }
}
