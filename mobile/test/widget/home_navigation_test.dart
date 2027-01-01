import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/home/models/home_dashboard.dart';
import 'package:roadmap/features/home/repositories/home_repository.dart';
import 'package:roadmap/features/home/views/home_screen.dart';
import 'package:roadmap/features/home/viewmodels/home_viewmodel.dart';

void main() {
  testWidgets('home uses the four Material 3 navigation destinations', (
    tester,
  ) async {
    final viewModel = AuthViewModel(
      StubAuthRepository(
        initialUser: const UserProfile(
          id: 1,
          displayName: 'Học viên',
          email: 'learner@example.test',
          level: 'A1',
          dailyGoalMinutes: 15,
        ),
      ),
    );
    await viewModel.checkAuthState();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: viewModel),
          ChangeNotifierProvider<HomeViewModel>(
            create: (_) => HomeViewModel(_TestHomeRepository()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('Xin chào, Học viên'), findsOneWidget);
    expect(find.text('A1 Cơ bản'), findsWidgets);
    expect(find.text('Bài học đã mở'), findsOneWidget);
    expect(find.text('Tiếp tục học'), findsOneWidget);
    expect(
      AppTheme.lightTheme.colorScheme.primaryContainer,
      AppColors.primaryContainer,
    );
    expect(AppTheme.lightTheme.textTheme.titleLarge?.fontSize, 18);
  });
}

class _TestHomeRepository implements HomeRepository {
  @override
  Future<HomeDashboard> fetchDashboard() async {
    return HomeDashboard(
      user: const UserProfile(
        id: 1,
        displayName: 'Học viên',
        email: 'learner@example.test',
        level: 'A1',
        dailyGoalMinutes: 15,
      ),
      progress: const ProgressSummary(
        level: 'A1',
        completedLessons: 0,
        totalLessons: 2,
        completionPercent: 0,
      ),
      currentLesson: const CurrentLesson(
        id: 42,
        title: 'Bài học đã mở',
        unitOrderIndex: 1,
        lessonOrderIndex: 1,
      ),
    );
  }
}
