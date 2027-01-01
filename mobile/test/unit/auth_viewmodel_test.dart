import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/network/api_exception.dart';
import 'package:roadmap/features/auth/models/google_auth_failure.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';

void main() {
  group('AuthViewModel Tests', () {
    late StubAuthRepository stubRepo;
    late AuthViewModel viewModel;

    setUp(() {
      stubRepo = StubAuthRepository();
      viewModel = AuthViewModel(stubRepo);
    });

    test('initial status is AuthStatus.initial', () {
      expect(viewModel.status, AuthStatus.initial);
      expect(viewModel.currentUser, isNull);
    });

    test(
      'checkAuthState sets status to unauthenticated when no user present',
      () async {
        await viewModel.checkAuthState();
        expect(viewModel.status, AuthStatus.unauthenticated);
        expect(viewModel.currentUser, isNull);
      },
    );

    test(
      'checkAuthState sets status to authenticated when user present',
      () async {
        stubRepo.setStubUser(
          const UserProfile(
            id: 1,
            displayName: 'Test User',
            email: 'test@example.com',
            level: 'A1',
            dailyGoalMinutes: 15,
          ),
        );

        await viewModel.checkAuthState();
        expect(viewModel.status, AuthStatus.authenticated);
        expect(viewModel.currentUser?.displayName, 'Test User');
      },
    );

    test('late profile sync cannot restore an account after logout', () async {
      final delayedRepository = _DelayedSyncRepository();
      var profileSyncCallbacks = 0;
      final delayedViewModel = AuthViewModel(
        delayedRepository,
        onProfileSynced: () async {
          profileSyncCallbacks++;
        },
      );

      final checking = delayedViewModel.checkAuthState();
      await delayedRepository.syncStarted.future;
      expect(await delayedViewModel.signOut(), isTrue);
      delayedRepository.profile.complete(
        const UserProfile(
          id: 1,
          displayName: 'Previous account',
          email: 'previous@example.test',
          level: 'A1',
          dailyGoalMinutes: 15,
        ),
      );
      await checking;

      expect(delayedViewModel.status, AuthStatus.unauthenticated);
      expect(delayedViewModel.currentUser, isNull);
      expect(profileSyncCallbacks, 0);
      delayedViewModel.dispose();
    });

    test('syncProfile updates user state to authenticated', () async {
      await viewModel.syncProfile();
      expect(viewModel.status, AuthStatus.authenticated);
      expect(viewModel.currentUser, isNotNull);
      expect(viewModel.currentUser?.displayName, contains('Học viên'));
    });

    test('signIn syncs the authenticated account with the backend', () async {
      final signedIn = await viewModel.signIn(
        email: 'learner@example.test',
        password: 'secure123',
      );

      expect(signedIn, isTrue);
      expect(viewModel.status, AuthStatus.authenticated);
      expect(viewModel.currentUser?.email, 'learner@example.test');
    });

    test(
      'backend sync failure is not reported as successful sign-in',
      () async {
        final failingViewModel = AuthViewModel(_SyncFailureRepository());

        final signedIn = await failingViewModel.signIn(
          email: 'learner@example.test',
          password: 'secure123',
        );

        expect(signedIn, isFalse);
        expect(failingViewModel.status, AuthStatus.error);
        expect(failingViewModel.currentUser, isNull);
        expect(failingViewModel.errorMessage, 'Không thể kết nối mạng.');
      },
    );

    test(
      'Google sign-in syncs the Firebase account with the backend',
      () async {
        final signedIn = await viewModel.signInWithGoogle();

        expect(signedIn, isTrue);
        expect(viewModel.status, AuthStatus.authenticated);
        expect(viewModel.currentUser?.email, 'google-test@example.test');
        expect(viewModel.isGoogleLoading, isFalse);
      },
    );

    test('Google sign-in cancellation does not show an error', () async {
      final canceledViewModel = AuthViewModel(_GoogleCanceledRepository());

      final signedIn = await canceledViewModel.signInWithGoogle();

      expect(signedIn, isFalse);
      expect(canceledViewModel.status, AuthStatus.unauthenticated);
      expect(canceledViewModel.errorMessage, isNull);
      expect(canceledViewModel.isLoading, isFalse);
    });

    test(
      'Google backend sync failure is not reported as successful sign-in',
      () async {
        final failingViewModel = AuthViewModel(_SyncFailureRepository());

        final signedIn = await failingViewModel.signInWithGoogle();

        expect(signedIn, isFalse);
        expect(failingViewModel.status, AuthStatus.error);
        expect(failingViewModel.currentUser, isNull);
        expect(failingViewModel.canSignOut, isTrue);
        expect(failingViewModel.errorMessage, 'Không thể kết nối mạng.');
      },
    );

    test('Google sign-in errors are shown without authenticating', () async {
      final failingViewModel = AuthViewModel(_GoogleUnknownRepository());

      final signedIn = await failingViewModel.signInWithGoogle();

      expect(signedIn, isFalse);
      expect(failingViewModel.status, AuthStatus.unauthenticated);
      expect(failingViewModel.currentUser, isNull);
      expect(failingViewModel.errorMessage, isNotEmpty);
      expect(failingViewModel.canSignOut, isFalse);
    });

    test('Google configuration errors are actionable', () async {
      final failingViewModel = AuthViewModel(_GoogleConfigurationRepository());

      final signedIn = await failingViewModel.signInWithGoogle();

      expect(signedIn, isFalse);
      expect(failingViewModel.status, AuthStatus.unauthenticated);
      expect(failingViewModel.errorMessage, contains('OAuth client'));
    });

    test('updateLearningProfile updates user level', () async {
      await viewModel.syncProfile();
      await viewModel.updateLearningProfile(
        level: 'B1',
        source: 'PLACEMENT',
        dailyGoalMinutes: 30,
      );

      expect(viewModel.currentUser?.level, 'B1');
      expect(viewModel.currentUser?.dailyGoalMinutes, 30);
    });

    test('loadProfile and updateProfile use repository profile data', () async {
      stubRepo.setStubUser(
        const UserProfile(
          id: 4,
          displayName: 'Before',
          email: 'before@example.test',
          level: 'A2',
          dailyGoalMinutes: 10,
        ),
      );

      await viewModel.loadProfile();
      final updated = await viewModel.updateProfile(
        displayName: 'After',
        dailyGoalMinutes: 20,
      );

      expect(updated, isTrue);
      expect(viewModel.currentUser?.displayName, 'After');
      expect(viewModel.currentUser?.dailyGoalMinutes, 20);
    });

    test('signOut resets user state to unauthenticated', () async {
      await viewModel.syncProfile();
      expect(viewModel.isAuthenticated, isTrue);

      await viewModel.signOut();
      expect(viewModel.status, AuthStatus.unauthenticated);
      expect(viewModel.currentUser, isNull);
    });

    test('Google account can sign out and sign in again', () async {
      expect(await viewModel.signInWithGoogle(), isTrue);
      expect(viewModel.currentUser?.email, 'google-test@example.test');

      expect(await viewModel.signOut(), isTrue);
      expect(viewModel.status, AuthStatus.unauthenticated);
      expect(viewModel.currentUser, isNull);

      expect(await viewModel.signInWithGoogle(), isTrue);
      expect(viewModel.status, AuthStatus.authenticated);
      expect(viewModel.currentUser?.email, 'google-test@example.test');
    });
  });
}

class _SyncFailureRepository extends StubAuthRepository {
  @override
  Future<UserProfile> syncProfile() async {
    throw const ApiException(
      code: 'NETWORK_ERROR',
      message: 'Không thể kết nối mạng.',
    );
  }
}

class _DelayedSyncRepository extends StubAuthRepository {
  final Completer<void> syncStarted = Completer<void>();
  final Completer<UserProfile> profile = Completer<UserProfile>();

  _DelayedSyncRepository()
    : super(
        initialUser: const UserProfile(
          id: 1,
          displayName: 'Previous account',
          email: 'previous@example.test',
          level: 'A1',
          dailyGoalMinutes: 15,
        ),
      );

  @override
  Future<UserProfile> syncProfile() {
    if (!syncStarted.isCompleted) syncStarted.complete();
    return profile.future;
  }
}

class _GoogleCanceledRepository extends StubAuthRepository {
  @override
  Future<void> signInWithGoogle() async {
    throw const GoogleAuthException(GoogleAuthFailure.cancelled);
  }
}

class _GoogleConfigurationRepository extends StubAuthRepository {
  @override
  Future<void> signInWithGoogle() async {
    throw const GoogleAuthException(GoogleAuthFailure.configuration);
  }
}

class _GoogleUnknownRepository extends StubAuthRepository {
  @override
  Future<void> signInWithGoogle() async {
    throw const GoogleAuthException(GoogleAuthFailure.unknown);
  }
}
