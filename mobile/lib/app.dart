import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_route_observer.dart';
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
import 'features/notification/repositories/api_notification_repository.dart';
import 'features/notification/repositories/notification_repository.dart';
import 'features/notification/services/notification_service.dart';
import 'features/notification/viewmodels/notification_viewmodel.dart';
import 'features/leaderboard/repositories/leaderboard_repository.dart';
import 'features/leaderboard/viewmodels/leaderboard_viewmodel.dart';
import 'features/streak/repositories/streak_repository.dart';
import 'features/streak/viewmodels/streak_viewmodel.dart';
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
        Provider<StreakRepository>(
          create: (context) => ApiStreakRepository(context.read<ApiClient>()),
        ),
        ChangeNotifierProvider<StreakViewModel>(
          create: (context) =>
              StreakViewModel(context.read<StreakRepository>()),
        ),
        Provider<LeaderboardRepository>(
          create: (context) =>
              ApiLeaderboardRepository(context.read<ApiClient>()),
        ),
        ChangeNotifierProvider<LeaderboardViewModel>(
          create: (context) =>
              LeaderboardViewModel(context.read<LeaderboardRepository>()),
        ),
        Provider<NotificationRepository>(
          create: (context) =>
              ApiNotificationRepository(context.read<ApiClient>()),
        ),
        Provider<NotificationService>(
          create: (_) =>
              FirebaseNotificationService(FirebaseMessaging.instance),
        ),
        ChangeNotifierProvider<NotificationViewModel>(
          create: (context) => NotificationViewModel(
            context.read<NotificationRepository>(),
            context.read<NotificationService>(),
            () => FirebaseAuth.instance.currentUser?.uid,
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
            final viewModel = AuthViewModel(
              context.read<AuthRepository>(),
              beforeAuthChange: () =>
                  context.read<NotificationViewModel>().prepareForAuthChange(),
              onProfileSynced: () =>
                  context.read<NotificationViewModel>().onProfileSynced(),
            );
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
        navigatorObservers: [appRouteObserver],
        scaffoldMessengerKey: _scaffoldMessengerKey,
        builder: (context, child) =>
            _NotificationMessageHost(child: child ?? const SizedBox.shrink()),
        home: const AuthGate(),
      ),
    );
  }
}

final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class _NotificationMessageHost extends StatefulWidget {
  final Widget child;

  const _NotificationMessageHost({required this.child});

  @override
  State<_NotificationMessageHost> createState() =>
      _NotificationMessageHostState();
}

class _NotificationMessageHostState extends State<_NotificationMessageHost> {
  String? _lastShownMessage;

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    if (!authViewModel.isAuthenticated) {
      _lastShownMessage = null;
      return widget.child;
    }

    final notificationViewModel = context.watch<NotificationViewModel>();
    final message = notificationViewModel.latestMessage;
    final displayText = message?.displayText;
    if (!notificationViewModel.isOptedIn ||
        !notificationViewModel.isRegistered ||
        displayText == null) {
      _lastShownMessage = null;
    } else if (displayText != _lastShownMessage) {
      _lastShownMessage = displayText;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !context.read<AuthViewModel>().isAuthenticated) {
          return;
        }
        final currentNotificationViewModel = context
            .read<NotificationViewModel>();
        if (!currentNotificationViewModel.isOptedIn ||
            !currentNotificationViewModel.isRegistered ||
            !identical(currentNotificationViewModel.latestMessage, message)) {
          return;
        }
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(displayText)),
        );
      });
    }
    return widget.child;
  }
}
