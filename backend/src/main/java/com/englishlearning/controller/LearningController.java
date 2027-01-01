package com.englishlearning.controller;

import com.englishlearning.dto.LearningProfileRequest;
import com.englishlearning.dto.LearningResponses.LessonDetail;
import com.englishlearning.dto.LearningResponses.Progress;
import com.englishlearning.dto.LearningResponses.Roadmap;
import com.englishlearning.dto.UserProfileResponse;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.LearningService;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class LearningController {

    private final LearningService learning;

    public LearningController(LearningService learning) {
        this.learning = learning;
    }

    @PutMapping("/me/learning-profile")
    public UserProfileResponse updateProfile(
            @AuthenticationPrincipal FirebasePrincipal principal,
            @Valid @RequestBody LearningProfileRequest request
    ) {
        return learning.updateProfile(principal.uid(), request);
    }

    @GetMapping("/roadmap")
    public Roadmap roadmap(@AuthenticationPrincipal FirebasePrincipal principal) {
        return learning.roadmap(principal.uid());
    }

    @GetMapping("/me/progress")
    public Progress progress(@AuthenticationPrincipal FirebasePrincipal principal) {
        return learning.progress(principal.uid());
    }

    @GetMapping("/lessons/{lessonId}")
    public LessonDetail lesson(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long lessonId) {
        return learning.lesson(principal.uid(), lessonId);
    }
}
