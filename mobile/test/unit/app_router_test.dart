import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/features/auth/views/login_screen.dart';
import 'package:roadmap/features/conversation/views/scenario_screen.dart';
import 'package:roadmap/features/home/views/home_screen.dart';
import 'package:roadmap/features/lesson/views/lesson_screen.dart';

void main() {
  group('AppRouter Tests', () {
    test('onGenerateRoute generates LoginScreen for login route', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.login),
      );
      expect(route, isA<MaterialPageRoute>());
      final pageRoute = route as MaterialPageRoute;
      expect(pageRoute.builder(MockBuildContext()), isA<LoginScreen>());
    });

    test('onGenerateRoute generates HomeScreen for home route', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.home),
      );
      expect(route, isA<MaterialPageRoute>());
      final pageRoute = route as MaterialPageRoute;
      expect(pageRoute.builder(MockBuildContext()), isA<HomeScreen>());
    });

    test('onGenerateRoute passes LessonRouteArgs to LessonScreen', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.lesson,
          arguments: LessonRouteArgs(lessonId: 42),
        ),
      );
      final pageRoute = route as MaterialPageRoute;
      final widget = pageRoute.builder(MockBuildContext()) as LessonScreen;
      expect(widget.lessonId, 42);
    });

    test('onGenerateRoute passes ScenarioRouteArgs to ScenarioScreen', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.scenario,
          arguments: ScenarioRouteArgs(scenarioId: 7),
        ),
      );
      final pageRoute = route as MaterialPageRoute;
      final widget = pageRoute.builder(MockBuildContext()) as ScenarioScreen;
      expect(widget.scenarioId, 7);
    });

    test('lesson route rejects missing arguments instead of using ID zero', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.lesson),
      );
      final widget = (route as MaterialPageRoute).builder(MockBuildContext());

      expect(widget, isA<Scaffold>());
    });
  });
}

class MockBuildContext extends Fake implements BuildContext {}
