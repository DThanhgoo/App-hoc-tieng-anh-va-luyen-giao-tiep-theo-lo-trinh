package com.englishlearning.service;

import com.englishlearning.dto.PatchProfileRequest;
import com.englishlearning.dto.UserProfileResponse;
import com.englishlearning.entity.User;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.repository.UserRepository;
import com.englishlearning.security.FirebasePrincipal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;

@Service
public class UserProfileService {

    private static final String DEFAULT_DISPLAY_NAME = "Learner";
    private static final int MAX_DISPLAY_NAME_LENGTH = 120;

    private final UserRepository userRepository;

    public UserProfileService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional
    public UserProfileResponse sync(FirebasePrincipal principal) {
        userRepository.upsertFromFirebase(
                principal.uid(),
                initialDisplayName(principal.displayName()),
                principal.email()
        );

        return findProfile(principal.uid());
    }

    @Transactional(readOnly = true)
    public UserProfileResponse get(String firebaseUid) {
        return findProfile(firebaseUid);
    }

    @Transactional
    public UserProfileResponse patch(
            String firebaseUid,
            PatchProfileRequest request
    ) {
        if (request.displayName() == null
                && request.dailyGoalMinutes() == null) {
            throw new ProfileValidationException(
                    Map.of("displayName", "Cần cung cấp ít nhất một trường để cập nhật")
            );
        }

        User user = userRepository.findByFirebaseUid(firebaseUid)
                .orElseThrow(() -> profileNotFound());

        String displayName = request.displayName() == null
                ? null
                : request.displayName().strip();
        user.updateProfile(displayName, request.dailyGoalMinutes());

        return UserProfileResponse.from(userRepository.save(user));
    }

    private UserProfileResponse findProfile(String firebaseUid) {
        return userRepository.findByFirebaseUid(firebaseUid)
                .map(UserProfileResponse::from)
                .orElseThrow(() -> profileNotFound());
    }

    private ResourceNotFoundException profileNotFound() {
        return new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng");
    }

    private String initialDisplayName(String firebaseDisplayName) {
        if (firebaseDisplayName == null || firebaseDisplayName.isBlank()) {
            return DEFAULT_DISPLAY_NAME;
        }
        String normalized = firebaseDisplayName.strip();
        return normalized.length() > MAX_DISPLAY_NAME_LENGTH
                ? normalized.substring(0, MAX_DISPLAY_NAME_LENGTH)
                : normalized;
    }
}
