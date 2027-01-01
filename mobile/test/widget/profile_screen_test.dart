import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/profile/views/profile_screen.dart';

void main() {
  testWidgets('profile edits name and daily goal through the view model', (
    tester,
  ) async {
    final viewModel = AuthViewModel(
      StubAuthRepository(
        initialUser: const UserProfile(
          id: 1,
          displayName: 'Test Learner',
          email: 'test@example.com',
          level: 'A2',
          dailyGoalMinutes: 15,
        ),
      ),
    );
    await viewModel.checkAuthState();

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('15 phút'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byTooltip('Chỉnh sửa hồ sơ'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-display-name')),
      'Updated Learner',
    );
    await tester.enterText(find.byKey(const Key('profile-daily-goal')), '25');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Updated Learner'), findsOneWidget);
    expect(find.text('25 phút'), findsOneWidget);
  });
}
