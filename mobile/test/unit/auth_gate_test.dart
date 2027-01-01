import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/routes/auth_gate.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/home/models/home_dashboard.dart';
import 'package:roadmap/features/home/repositories/home_repository.dart';
import 'package:roadmap/features/home/viewmodels/home_viewmodel.dart';
import 'package:roadmap/features/home/views/home_screen.dart';
import 'package:roadmap/features/onboarding/views/onboarding_screen.dart';

void main() {
  testWidgets('authenticated user without a level is routed to onboarding', (
    tester,
  ) async {
    final viewModel = AuthViewModel(
      StubAuthRepository(
        initialUser: const UserProfile(
          id: 1,
          displayName: 'Learner',
          email: 'learner@example.test',
          dailyGoalMinutes: 15,
        ),
      ),
    );
    await viewModel.checkAuthState();

    await tester.pumpWidget(_gateApp(viewModel));

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('authenticated user with a level is routed to home', (
    tester,
  ) async {
    final viewModel = AuthViewModel(
      StubAuthRepository(
        initialUser: const UserProfile(
          id: 1,
          displayName: 'Learner',
          email: 'learner@example.test',
          level: 'A1',
          dailyGoalMinutes: 15,
        ),
      ),
    );
    await viewModel.checkAuthState();

    await tester.pumpWidget(_gateApp(viewModel));

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('auth check failure is shown with a retry action', (
    tester,
  ) async {
    final viewModel = AuthViewModel(_FailingAuthRepository());
    await viewModel.checkAuthState();

    await tester.pumpWidget(_gateApp(viewModel));

    expect(find.text('Đã xảy ra lỗi. Vui lòng thử lại.'), findsOneWidget);
    expect(find.text('internal auth failure'), findsNothing);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}

Widget _gateApp(AuthViewModel viewModel) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthViewModel>.value(value: viewModel),
      ChangeNotifierProvider<HomeViewModel>(
        create: (_) => HomeViewModel(_GateHomeRepository()),
      ),
    ],
    child: const MaterialApp(home: AuthGate()),
  );
}

class _FailingAuthRepository extends StubAuthRepository {
  @override
  Future<bool> isAuthenticated() async {
    throw StateError('internal auth failure');
  }
}

class _GateHomeRepository implements HomeRepository {
  @override
  Future<HomeDashboard> fetchDashboard() async {
    return HomeDashboard(
      user: const UserProfile(
        id: 1,
        displayName: 'Learner',
        email: 'learner@example.test',
        level: 'A1',
        dailyGoalMinutes: 15,
      ),
      progress: const ProgressSummary(
        level: 'A1',
        completedLessons: 0,
        totalLessons: 0,
        completionPercent: 0,
      ),
      currentLesson: null,
    );
  }
}
