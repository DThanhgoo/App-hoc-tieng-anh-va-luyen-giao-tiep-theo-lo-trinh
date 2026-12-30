import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_routes.dart';
import 'core/routes/auth_gate.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/stub_auth_repository.dart';
import 'features/auth/viewmodels/auth_viewmodel.dart';

class EnglishLearningApp extends StatelessWidget {
  final AppConfig config;
  final AuthRepository? customAuthRepository;

  const EnglishLearningApp({
    super.key,
    required this.config,
    this.customAuthRepository,
  });

  @override
  Widget build(BuildContext context) {
    final authRepository = customAuthRepository ?? StubAuthRepository();

    return MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),
        Provider<AuthRepository>.value(value: authRepository),
        ProxyProvider<AuthRepository, ApiClient>(
          update: (_, authRepo, _) => ApiClient(
            config: config,
            tokenSupplier: () => authRepo.getIdToken(),
          ),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) {
            final viewModel = AuthViewModel(authRepository);
            viewModel.checkAuthState();
            return viewModel;
          },
        ),
      ],
      child: MaterialApp(
        title: config.appName,
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: const AuthGate(),
      ),
    );
  }
}
