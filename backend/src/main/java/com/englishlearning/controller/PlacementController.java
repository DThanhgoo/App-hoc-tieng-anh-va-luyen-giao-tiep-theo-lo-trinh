package com.englishlearning.controller;

import com.englishlearning.dto.PlacementPayloads.AttemptRequest;
import com.englishlearning.dto.PlacementPayloads.Questions;
import com.englishlearning.dto.PlacementPayloads.Result;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.PlacementService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/placement")
public class PlacementController {

    private final PlacementService placement;

    public PlacementController(PlacementService placement) {
        this.placement = placement;
    }

    @GetMapping("/questions")
    public Questions questions() {
        return placement.questions();
    }

    @PostMapping("/attempts")
    @ResponseStatus(HttpStatus.CREATED)
    public Result submit(
            @AuthenticationPrincipal FirebasePrincipal principal,
            @RequestHeader(value = "Idempotency-Key", required = false) String key,
            @Valid @RequestBody AttemptRequest request
    ) {
        return placement.submit(principal.uid(), request, parseKey(key));
    }

    @GetMapping("/attempts/latest")
    public Result latest(@AuthenticationPrincipal FirebasePrincipal principal) {
        return placement.latest(principal.uid());
    }

    private UUID parseKey(String key) {
        if (key == null) {
            return null;
        }
        try {
            UUID uuid = UUID.fromString(key);
            if (uuid.toString().equalsIgnoreCase(key)) {
                return uuid;
            }
        } catch (IllegalArgumentException ignored) {
            // Map malformed keys to the standard validation response.
        }
        throw new ProfileValidationException(Map.of("Idempotency-Key", "Cần cung cấp UUID hợp lệ"));
    }
}
