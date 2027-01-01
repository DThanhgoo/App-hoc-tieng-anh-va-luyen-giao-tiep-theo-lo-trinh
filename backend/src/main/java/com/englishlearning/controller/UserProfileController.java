package com.englishlearning.controller;

import com.englishlearning.dto.PatchProfileRequest;
import com.englishlearning.dto.UserProfileResponse;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.UserProfileService;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/me")
public class UserProfileController {

    private final UserProfileService userProfileService;

    public UserProfileController(UserProfileService userProfileService) {
        this.userProfileService = userProfileService;
    }

    @PostMapping("/sync")
    public UserProfileResponse sync(
            @AuthenticationPrincipal FirebasePrincipal principal
    ) {
        return userProfileService.sync(principal);
    }

    @GetMapping
    public UserProfileResponse get(
            @AuthenticationPrincipal FirebasePrincipal principal
    ) {
        return userProfileService.get(principal.uid());
    }

    @PatchMapping
    public UserProfileResponse patch(
            @AuthenticationPrincipal FirebasePrincipal principal,
            @Valid @RequestBody PatchProfileRequest request
    ) {
        return userProfileService.patch(principal.uid(), request);
    }
}
