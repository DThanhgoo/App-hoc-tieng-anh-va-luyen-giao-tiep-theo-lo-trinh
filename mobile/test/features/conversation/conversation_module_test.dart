import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/core/network/api_exception.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/conversation/repositories/mock_conversation_repository.dart';
import 'package:roadmap/features/conversation/repositories/remote_conversation_repository.dart';
import 'package:roadmap/features/conversation/viewmodels/conversation_hub_viewmodel.dart';
import 'package:roadmap/features/conversation/viewmodels/scenario_viewmodel.dart';
import 'package:roadmap/features/conversation/views/conversation_screen.dart';
import 'package:roadmap/features/conversation/views/scenario_screen.dart';
import 'package:roadmap/features/speech/speech.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final dynamic Function(RequestOptions options) responder;

  _RecordingAdapter(this.responder);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final payload = responder(options);
    return ResponseBody.fromString(
      payload as String,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('RemoteConversationRepository (API Contract)', () {
    test('calls GET /scenarios, GET /scenarios/{id}, and POST /complete', () async {
      final adapter = _RecordingAdapter((options) {
        if (options.path == '/scenarios') {
          return '{"items":[{"id":1,"title":"Coffee Shop","level":"A2","description":"Order coffee"},{"id":2,"title":"Hotel","level":"B1","description":"Check in"}]}';
        }
        if (options.path == '/scenarios/1') {
          return '{"id":1,"title":"Coffee Shop","level":"A2","description":"Order coffee","steps":[{"id":12,"orderIndex":2,"partnerText":"For here or to go?","hints":["Tra loi"],"expectedResponses":["To go please."]},{"id":11,"orderIndex":1,"partnerText":"What can I get you?","hints":["Goi mon"],"expectedResponses":["Iced latte please."]}]}';
        }
        if (options.path == '/scenarios/1/complete') {
          return '{"completed":true}';
        }
        return '{}';
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080/api/v1'))
        ..httpClientAdapter = adapter;
      final apiClient = ApiClient(config: AppConfig.dev(), customDio: dio);
      final repo = RemoteConversationRepository(apiClient: apiClient);

      final scenarios = await repo.getScenarios(level: 'A2');
      expect(scenarios.length, 1);
      expect(scenarios.first.title, 'Coffee Shop');
      expect(adapter.requests.first.queryParameters['level'], 'A2');

      final detail = await repo.getScenarioDetail(1);
      expect(detail.steps.length, 2);
      expect(detail.steps.first.orderIndex, 1);
      expect(detail.steps.last.orderIndex, 2);

      final completion = await repo.completeScenario(1);
      expect(completion.completed, isTrue);
      expect(adapter.requests.last.method, 'POST');
      expect(adapter.requests.last.path, '/scenarios/1/complete');
    });
  });

  group('ConversationHubViewModel & ScenarioViewModel (CV-01, CV-02)', () {
    test(
      'ConversationHubViewModel handles success, empty, and error states',
      () async {
        final successVm = ConversationHubViewModel(
          repository: MockConversationRepository(),
        );
        await successVm.loadScenarios(level: 'A2');
        expect(successVm.status, ConversationHubStatus.success);
        expect(successVm.scenarios.length, 1);
        expect(successVm.scenarios.first.level, 'A2');

        final emptyVm = ConversationHubViewModel(
          repository: MockConversationRepository(scenarios: const []),
        );
        await emptyVm.loadScenarios(level: 'A2');
        expect(emptyVm.status, ConversationHubStatus.empty);

        final errorVm = ConversationHubViewModel(
          repository: MockConversationRepository(
            errorToThrow: const ApiException(
              statusCode: 503,
              message: 'Máy chủ tạm thời gián đoạn.',
            ),
          ),
        );
        await errorVm.loadScenarios(level: 'A2');
        expect(errorVm.status, ConversationHubStatus.error);
        expect(errorVm.errorMessage, 'Máy chủ tạm thời gián đoạn.');
      },
    );

    test('ScenarioViewModel enables complete only on last step and handles error honestly', () async {
      final repo = MockConversationRepository();
      final vm = ScenarioViewModel(repository: repo, scenarioId: 1);
      await vm.loadScenario();

      expect(vm.status, ScenarioLoadStatus.ready);
      expect(vm.totalSteps, 3);
      expect(vm.showHints, isFalse);
      expect(vm.canComplete, isFalse);

      vm.toggleHints();
      expect(vm.showHints, isTrue);

      expect(vm.nextStep(learnerResponse: 'Hi! My name is Duc.'), isTrue);
      expect(vm.currentStepIndex, 1);
      expect(vm.showHints, isFalse);
      expect(vm.canComplete, isFalse);

      expect(vm.nextStep(learnerResponse: 'I am from Vietnam.'), isTrue);
      expect(vm.currentStepIndex, 2);
      expect(vm.isLastStep, isTrue);
      expect(vm.canComplete, isTrue);

      final completed = await vm.completeScenario(
        finalLearnerResponse: 'I like reading books.',
      );
      expect(completed, isTrue);
      expect(vm.isCompleted, isTrue);
      expect(repo.completedScenarioIds.contains(1), isTrue);
    });
  });

  group('Conversation & Scenario Widget Tests', () {
    testWidgets(
      'ConversationScreen filters scenarios by user level and navigates cleanly on narrow screen',
      (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authVm = AuthViewModel(
          StubAuthRepository(
            initialUser: const UserProfile(
              id: 1,
              displayName: 'Duc',
              email: 'duc@example.test',
              level: 'A2',
              dailyGoalMinutes: 15,
            ),
          ),
        );
        await authVm.checkAuthState();

        String? pushedRoute;
        Object? pushedArgs;

        await tester.pumpWidget(
          ChangeNotifierProvider<AuthViewModel>.value(
            value: authVm,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: ConversationScreen(
                repository: MockConversationRepository(),
                useMockData: true,
              ),
              onGenerateRoute: (settings) {
                pushedRoute = settings.name;
                pushedArgs = settings.arguments;
                return MaterialPageRoute(
                  builder: (_) => const Scaffold(body: Text('Navigated')),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('A2 Sơ trung cấp'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('At the Coffee Shop'), 100);
        expect(find.text('At the Coffee Shop'), findsOneWidget);
        expect(find.text('Hotel Check-in'), findsNothing);

        await tester.tap(find.text('At the Coffee Shop'));
        await tester.pumpAndSettle();

        expect(pushedRoute, AppRoutes.scenario);
        expect((pushedArgs as ScenarioRouteArgs).scenarioId, 2);
      },
    );

    testWidgets(
      'ScenarioScreen reveals hints on demand, plays TTS, and completes on last step',
      (tester) async {
        final repo = MockConversationRepository();
        final speech = MockSpeechService(autoCompleteTts: true);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: ScenarioScreen(
              scenarioId: 1,
              repository: repo,
              speechService: speech,
              useMockData: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('1/3 lượt'), findsOneWidget);
        expect(
          find.text('Hi! Welcome to our English class. What is your name?'),
          findsOneWidget,
        );
        expect(
          find.text('"Hi! My name is Minh. Nice to meet you."'),
          findsNothing,
        );

        await tester.tap(find.text('Nghe'));
        await tester.pumpAndSettle();
        expect(speech.speakCallCount, 1);

        await tester.tap(find.text('Xem gợi ý'));
        await tester.pumpAndSettle();
        expect(
          find.text('"Hi! My name is Minh. Nice to meet you."'),
          findsOneWidget,
        );

        await tester.tap(find.text('Bước tiếp theo'));
        await tester.pumpAndSettle();
        expect(find.text('2/3 lượt'), findsOneWidget);

        await tester.tap(find.text('Bước tiếp theo'));
        await tester.pumpAndSettle();
        expect(find.text('3/3 lượt'), findsOneWidget);

        await tester.tap(find.text('Hoàn thành'));
        await tester.pumpAndSettle();

        expect(find.text('Đã hoàn thành kịch bản!'), findsOneWidget);
        expect(repo.completedScenarioIds.contains(1), isTrue);
      },
    );
  });
}
