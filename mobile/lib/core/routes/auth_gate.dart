import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../features/auth/viewmodels/auth_viewmodel.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/onboarding/views/onboarding_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        switch (authViewModel.status) {
          case AuthStatus.initial:
          case AuthStatus.loading:
            return const Scaffold(
              body: LoadingView(message: 'Đang kiểm tra trạng thái...'),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.authenticated:
            final user = authViewModel.currentUser;
            if (user == null || user.level == null || user.level!.isEmpty) {
              return const OnboardingScreen();
            }
            return const HomeScreen();
          case AuthStatus.error:
            return Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: ErrorView(
                        message: authViewModel.errorMessage ?? 'Không thể kiểm tra trạng thái đăng nhập. Vui lòng thử lại.',
                        onRetry: authViewModel.checkAuthState,
                      ),
                    ),
                    if (authViewModel.canSignOut)
                      TextButton(
                        onPressed: authViewModel.isLoading
                            ? null
                            : authViewModel.signOut,
                        child: const Text('Đăng xuất'),
                      ),
                  ],
                ),
              ),
            );
        }
      },
    );
  }
}
