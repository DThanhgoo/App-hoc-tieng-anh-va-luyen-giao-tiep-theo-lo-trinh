import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_routes.dart';
import 'core/routes/auth_gate.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/repositories/firebase_auth_repository.dart';
import 'features/auth/services/firebase_auth_service.dart';
import 'features/auth/viewmodels/auth_viewmodel.dart';
import 'features/home/repositories/api_home_repository.dart';
import 'features/home/repositories/home_repository.dart';
import 'features/home/viewmodels/home_viewmodel.dart';
import 'features/speech/speech.dart';

class EnglishLearningApp extends StatelessWidget {
  final AppConfig config;
  final AuthRepository? customAuthRepository;
  final SpeechService? customSpeechService;

  const EnglishLearningApp({
    super.key,
    required this.config,
    this.customAuthRepository,
    this.customSpeechService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppConfig>.value(value: config),
        Provider<ApiClient>(
          create: (_) => ApiClient(
            config: config,
            tokenSupplier: () async =>
                await FirebaseAuth.instance.currentUser?.getIdToken(),
          ),
        ),
        Provider<AuthRepository>(
          create: (context) =>
              customAuthRepository ??
              FirebaseAuthRepository(
                authService: FirebaseAuthService(FirebaseAuth.instance),
                apiClient: context.read<ApiClient>(),
              ),
        ),
        Provider<HomeRepository>(
          create: (context) => ApiHomeRepository(
            authRepository: context.read<AuthRepository>(),
            apiClient: context.read<ApiClient>(),
          ),
        ),
        if (customSpeechService != null)
          Provider<SpeechService>.value(value: customSpeechService!)
        else
          Provider<SpeechService>(
            create: (_) => AndroidSpeechService(),
            dispose: (_, service) => service.dispose(),
          ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) {
            final viewModel = AuthViewModel(context.read<AuthRepository>());
            unawaited(viewModel.start());
            return viewModel;
          },
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(context.read<HomeRepository>()),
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
