import 'package:material_ui/material_ui.dart';

import '../../features/ai_tutor/views/ai_tutor_screen.dart';
import '../../features/auth/views/forgot_password_screen.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/register_screen.dart';
import '../../features/conversation/views/conversation_screen.dart';
import '../../features/conversation/views/scenario_screen.dart';
import '../../features/home/views/home_screen.dart';
import '../../features/leaderboard/views/leaderboard_screen.dart';
import '../../features/lesson/views/lesson_screen.dart';
import '../../features/listening/views/listening_screen.dart';
import '../../features/notification/views/notification_screen.dart';
import '../../features/onboarding/views/onboarding_screen.dart';
import '../../features/onboarding/views/placement_screen.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/progress/views/progress_screen.dart';
import '../../features/quiz/views/quiz_screen.dart';
import '../../features/roadmap/views/roadmap_screen.dart';
import '../../features/streak/views/streak_screen.dart';

class LessonRouteArgs {
  final int lessonId;
  const LessonRouteArgs({required this.lessonId});
}

class ScenarioRouteArgs {
  final int scenarioId;
  const ScenarioRouteArgs({required this.scenarioId});
}

class AiTutorRouteArgs {
  final int? scenarioId;
  const AiTutorRouteArgs({this.scenarioId});
}

class AppRoutes {
  AppRoutes._();

  static const String root = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String profile = '/profile';

  static const String onboarding = '/onboarding';
  static const String placement = '/placement';
  static const String roadmap = '/roadmap';

  static const String lesson = '/lesson';
  static const String quiz = '/quiz';
  static const String progress = '/progress';

  static const String listening = '/listening';
  static const String conversation = '/conversation';
  static const String scenario = '/scenario';
  static const String aiTutor = '/ai-tutor';

  static const String streak = '/streak';
  static const String notifications = '/notifications';
  static const String leaderboard = '/leaderboard';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.placement:
        return MaterialPageRoute(builder: (_) => const PlacementScreen());
      case AppRoutes.roadmap:
        return MaterialPageRoute(builder: (_) => const RoadmapScreen());

      case AppRoutes.lesson:
        final args = settings.arguments;
        if (args is! LessonRouteArgs || args.lessonId <= 0) {
          return _invalidArgumentsRoute();
        }
        return MaterialPageRoute(
          builder: (_) => LessonScreen(lessonId: args.lessonId),
        );
      case AppRoutes.quiz:
        final args = settings.arguments;
        if (args is! LessonRouteArgs || args.lessonId <= 0) {
          return _invalidArgumentsRoute();
        }
        return MaterialPageRoute(
          builder: (_) => QuizScreen(lessonId: args.lessonId),
        );
      case AppRoutes.progress:
        return MaterialPageRoute(builder: (_) => const ProgressScreen());

      case AppRoutes.listening:
        final args = settings.arguments;
        if (args is! LessonRouteArgs || args.lessonId <= 0) {
          return _invalidArgumentsRoute();
        }
        return MaterialPageRoute(
          builder: (_) => ListeningScreen(lessonId: args.lessonId),
        );
      case AppRoutes.conversation:
        return MaterialPageRoute(builder: (_) => const ConversationScreen());
      case AppRoutes.scenario:
        final args = settings.arguments;
        if (args is! ScenarioRouteArgs || args.scenarioId <= 0) {
          return _invalidArgumentsRoute();
        }
        return MaterialPageRoute(
          builder: (_) => ScenarioScreen(scenarioId: args.scenarioId),
        );
      case AppRoutes.aiTutor:
        final args = settings.arguments;
        if (args != null && args is! AiTutorRouteArgs) {
          return _invalidArgumentsRoute();
        }
        return MaterialPageRoute(
          builder: (_) => AiTutorScreen(
            scenarioId: (args as AiTutorRouteArgs?)?.scenarioId,
          ),
        );

      case AppRoutes.streak:
        return MaterialPageRoute(builder: (_) => const StreakScreen());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case AppRoutes.leaderboard:
        return MaterialPageRoute(builder: (_) => const LeaderboardScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Không tìm thấy màn hình')),
            body: Center(
              child: Text('Không tìm thấy đường dẫn: ${settings.name}'),
            ),
          ),
        );
    }
  }

  static MaterialPageRoute<dynamic> _invalidArgumentsRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Không thể mở màn hình')),
        body: const Center(
          child: Text('Thông tin điều hướng không hợp lệ. Vui lòng thử lại.'),
        ),
      ),
    );
  }
}
