package com.englishlearning;

import com.englishlearning.config.SecurityConfig;
import com.englishlearning.controller.HealthController;
import com.englishlearning.controller.LearningController;
import com.englishlearning.controller.UserProfileController;
import com.englishlearning.dto.LearningProfileRequest;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.service.LearningService;
import com.englishlearning.dto.PatchProfileRequest;
import com.englishlearning.dto.UserProfileResponse;
import com.englishlearning.exception.ApiExceptionHandler;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.UserProfileService;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.http.HttpStatus;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Map;

import static org.hamcrest.Matchers.nullValue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(controllers = {
        HealthController.class,
        LearningController.class,
        UserProfileController.class
})
@Import({SecurityConfig.class, ApiExceptionHandler.class})
class BackendApplicationTests {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private FirebaseAuth firebaseAuth;

    @MockitoBean
    private UserProfileService userProfileService;

    @MockitoBean
    private LearningService learningService;

    @Test
    void learningProfileReadsFlutterPayloadAndUsesTokenUid() throws Exception {
        mockFirebaseToken("authenticated-uid");
        var request = new LearningProfileRequest(
                LearningProfileRequest.LevelCode.A1, LearningProfileRequest.Source.SELF_SELECTED, 15
        );
        when(learningService.updateProfile("authenticated-uid", request))
                .thenReturn(new UserProfileResponse(7L, "Learner", "user@example.test", "A1", 15));

        mockMvc.perform(put("/api/v1/me/learning-profile")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"level":"A1","source":"SELF_SELECTED","dailyGoalMinutes":15,"userId":99}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.level").value("A1"))
                .andExpect(jsonPath("$.dailyGoalMinutes").value(15));
        verify(learningService).updateProfile("authenticated-uid", request);
    }

    @Test
    void learningProfileRejectsInvalidDailyGoal() throws Exception {
        mockFirebaseToken("authenticated-uid");
        mockMvc.perform(put("/api/v1/me/learning-profile")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"level":"A1","source":"SELF_SELECTED","dailyGoalMinutes":0}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.dailyGoalMinutes").exists());
    }

    @Test
    void roadmapRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/api/v1/roadmap")).andExpect(status().isUnauthorized());
    }

    @Test
    void lessonLockUsesContractErrorEnvelope() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(learningService.lesson("authenticated-uid", 2L))
                .thenThrow(new LearningAccessException(HttpStatus.FORBIDDEN, "LESSON_LOCKED", "Bài học chưa được mở"));
        mockMvc.perform(get("/api/v1/lessons/2").header("Authorization", "Bearer valid-token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("LESSON_LOCKED"));
    }

    @Test
    void healthIsPublic() throws Exception {
        mockMvc.perform(get("/api/v1/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ok"));
    }

    @Test
    void profileRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/api/v1/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }

    @Test
    void invalidFirebaseTokenIsUnauthorized() throws Exception {
        when(firebaseAuth.verifyIdToken("fake-token", true))
                .thenThrow(new IllegalArgumentException("Invalid token"));

        mockMvc.perform(get("/api/v1/me")
                        .header("Authorization", "Bearer fake-token"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }

    @Test
    void profileUsesAuthenticatedUidAndIgnoresClientUid() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(userProfileService.patch(
                eq("authenticated-uid"),
                any(PatchProfileRequest.class)
        )).thenReturn(new UserProfileResponse(
                7L,
                "Updated name",
                "user@example.test",
                null,
                25
        ));

        mockMvc.perform(patch("/api/v1/me")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "firebaseUid": "different-user",
                                  "displayName": "Updated name",
                                  "dailyGoalMinutes": 25
                                }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(7))
                .andExpect(jsonPath("$.displayName").value("Updated name"))
                .andExpect(jsonPath("$.dailyGoalMinutes").value(25));

        verify(userProfileService).patch(
                eq("authenticated-uid"),
                any(PatchProfileRequest.class)
        );
    }

    @Test
    void invalidProfilePatchReturnsContractValidationError() throws Exception {
        mockFirebaseToken("authenticated-uid");

        mockMvc.perform(patch("/api/v1/me")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"displayName":"   ","dailyGoalMinutes":0}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
                .andExpect(jsonPath("$.fieldErrors.displayName").exists())
                .andExpect(jsonPath("$.fieldErrors.dailyGoalMinutes").exists());
    }

    @Test
    void patchCanUpdateOnlyDailyGoal() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(userProfileService.patch(
                eq("authenticated-uid"),
                eq(new PatchProfileRequest(null, 30))
        )).thenReturn(new UserProfileResponse(
                7L,
                "Existing name",
                "user@example.test",
                null,
                30
        ));

        mockMvc.perform(patch("/api/v1/me")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"dailyGoalMinutes":30}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.displayName").value("Existing name"))
                .andExpect(jsonPath("$.dailyGoalMinutes").value(30));

        verify(userProfileService).patch(
                eq("authenticated-uid"),
                eq(new PatchProfileRequest(null, 30))
        );
    }

    @Test
    void emptyProfilePatchIsRejected() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(userProfileService.patch(
                eq("authenticated-uid"),
                any(PatchProfileRequest.class)
        )).thenThrow(new ProfileValidationException(
                Map.of("displayName", "Cần ít nhất một trường")
        ));

        mockMvc.perform(patch("/api/v1/me")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_ERROR"));
    }

    @Test
    void missingProfileReturnsNotFound() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(userProfileService.get("authenticated-uid"))
                .thenThrow(new ResourceNotFoundException("Không tìm thấy hồ sơ"));

        mockMvc.perform(get("/api/v1/me")
                        .header("Authorization", "Bearer valid-token"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("NOT_FOUND"));
    }

    @Test
    void syncUsesAuthenticatedFirebasePrincipal() throws Exception {
        mockFirebaseToken("authenticated-uid");
        when(userProfileService.sync(any(FirebasePrincipal.class)))
                .thenReturn(new UserProfileResponse(
                        9L,
                        "Learner",
                        "user@example.test",
                        null,
                        15
                ));

        mockMvc.perform(post("/api/v1/me/sync")
                        .header("Authorization", "Bearer valid-token")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(9))
                .andExpect(jsonPath("$.level").value(nullValue()));

        verify(userProfileService).sync(any(FirebasePrincipal.class));
    }

    private void mockFirebaseToken(String uid) throws Exception {
        FirebaseToken firebaseToken = mock(FirebaseToken.class);
        when(firebaseToken.getUid()).thenReturn(uid);
        when(firebaseToken.getEmail()).thenReturn("user@example.test");
        when(firebaseToken.getName()).thenReturn("Firebase name");
        when(firebaseAuth.verifyIdToken("valid-token", true))
                .thenReturn(firebaseToken);
    }
}
