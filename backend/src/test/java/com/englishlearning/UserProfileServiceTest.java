package com.englishlearning;

import com.englishlearning.entity.User;
import com.englishlearning.repository.UserRepository;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.UserProfileService;
import org.junit.jupiter.api.Test;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class UserProfileServiceTest {

    @Test
    void syncUsesFirebaseIdentityAndReturnsThePersistedProfile() {
        UserRepository userRepository = mock(UserRepository.class);
        User user = mock(User.class);
        UserProfileService service = new UserProfileService(userRepository);
        FirebasePrincipal principal = new FirebasePrincipal(
                "firebase-uid",
                "learner@example.test",
                "Firebase name"
        );

        when(userRepository.findByFirebaseUid("firebase-uid"))
                .thenReturn(Optional.of(user));
        when(user.getId()).thenReturn(12L);
        when(user.getDisplayName()).thenReturn("Saved name");
        when(user.getEmail()).thenReturn("learner@example.test");
        when(user.getDailyGoalMinutes()).thenReturn(20);

        var first = service.sync(principal);
        var second = service.sync(principal);

        assertEquals(first, second);
        assertEquals(12L, first.id());
        assertEquals("Saved name", first.displayName());
        verify(userRepository, times(2)).upsertFromFirebase(
                "firebase-uid",
                "Firebase name",
                "learner@example.test"
        );
        verify(userRepository, times(2)).findByFirebaseUid("firebase-uid");
    }
}
