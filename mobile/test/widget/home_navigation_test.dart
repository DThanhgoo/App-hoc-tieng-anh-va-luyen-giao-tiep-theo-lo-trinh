import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/home/views/home_screen.dart';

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
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(
      AppTheme.lightTheme.colorScheme.primaryContainer,
      AppColors.primaryContainer,
    );
    expect(AppTheme.lightTheme.textTheme.titleLarge?.fontSize, 18);
  });
}
