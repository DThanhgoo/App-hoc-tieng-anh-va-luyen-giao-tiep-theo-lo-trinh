import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/core/network/api_exception.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/ai_tutor/models/ai_tutor_models.dart';
import 'package:roadmap/features/ai_tutor/repositories/mock_ai_tutor_repository.dart';
import 'package:roadmap/features/ai_tutor/repositories/remote_ai_tutor_repository.dart';
import 'package:roadmap/features/ai_tutor/utils/client_message_id_generator.dart';
import 'package:roadmap/features/ai_tutor/viewmodels/ai_tutor_viewmodel.dart';
import 'package:roadmap/features/ai_tutor/views/ai_tutor_screen.dart';
import 'package:roadmap/features/speech/speech.dart';

class _AiTutorAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == '/conversations' && options.method == 'POST') {
      return ResponseBody.fromString(
        jsonEncode({
          'id': 42,
          'level': 'A2',
          'scenarioId': 2,
          'createdAt': '2027-01-01T10:00:00Z',
        }),
        201,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/conversations/42/messages' &&
        options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'id': 1,
              'role': 'ASSISTANT',
              'text': 'Hello! What would you like to order?',
              'createdAt': '2027-01-01T10:00:01Z',
            },
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/conversations/42/messages' &&
        options.method == 'POST') {
      final body = options.data as Map<String, dynamic>;
      return ResponseBody.fromString(
        jsonEncode({
          'userMessage': {
            'id': 2,
            'role': 'USER',
            'text': body['text'],
            'createdAt': '2027-01-01T10:00:05Z',
          },
          'assistantMessage': {
            'id': 3,
            'role': 'ASSISTANT',
            'text': 'Sure! Would you like it hot or iced?',
            'createdAt': '2027-01-01T10:00:06Z',
          },
        }),
        201,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{}', 404);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ClientMessageIdGenerator', () {
    test('generates unique valid UUID v4 identifiers', () {
      final generator = ClientMessageIdGenerator();
      final uuidV4Pattern = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final id1 = generator.nextId();
      final id2 = generator.nextId();

      expect(uuidV4Pattern.hasMatch(id1), isTrue);
      expect(uuidV4Pattern.hasMatch(id2), isTrue);
      expect(id1, isNot(equals(id2)));
    });
  });

  group('RemoteAiTutorRepository (API Contract CV-04)', () {
    test(
      'creates session, loads history, and sends message with clientMessageId',
      () async {
        final adapter = _AiTutorAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080/api/v1'))
          ..httpClientAdapter = adapter;
        final apiClient = ApiClient(config: AppConfig.dev(), customDio: dio);
        final repo = RemoteAiTutorRepository(apiClient: apiClient);

        final session = await repo.createSession(scenarioId: 2);
        expect(session.id, 42);
        expect(session.level, 'A2');
        expect(session.scenarioId, 2);

        final history = await repo.getMessages(42);
        expect(history.length, 1);
        expect(history.first.isAssistant, isTrue);

        final result = await repo.sendMessage(
          sessionId: 42,
          clientMessageId: '11111111-1111-4111-8111-111111111111',
          text: 'One latte please.',
        );
        expect(result.userMessage.text, 'One latte please.');
        expect(
          result.assistantMessage.text,
          'Sure! Would you like it hot or iced?',
        );
        expect(adapter.requests.last.data, {
          'clientMessageId': '11111111-1111-4111-8111-111111111111',
          'text': 'One latte please.',
        });
      },
    );
  });

  group('AiTutorViewModel (CV-03, CV-04)', () {
    test('reuses exact clientMessageId on retry after 429 error and never fakes AI reply', () async {
      final repo = MockAiTutorRepository(
        sendMessageError: const ApiException(
          statusCode: 429,
          code: 'QUOTA_EXCEEDED',
          message: 'Too many requests',
        ),
      );
      final vm = AiTutorViewModel(repository: repo);
      await vm.initializeSession();

      final firstAttempt = await vm.sendMessage('Hello AI tutor');
      expect(firstAttempt, isFalse);
      expect(vm.messages, isEmpty);
      expect(vm.failedMessage, isNotNull);
      expect(vm.failedMessage!.statusCode, 429);
      final originalClientId = vm.failedMessage!.clientMessageId;

      // Backend recovers; retry must reuse originalClientId.
      repo.sendMessageError = null;
      final retryAttempt = await vm.retryFailedMessage();
      expect(retryAttempt, isTrue);
      expect(vm.failedMessage, isNull);
      expect(vm.messages.length, 2);
      expect(repo.receivedClientMessageIds, [
        originalClientId,
        originalClientId,
      ]);
    });

    test('validates empty and overly long messages', () async {
      final vm = AiTutorViewModel(repository: MockAiTutorRepository());
      await vm.initializeSession();

      expect(await vm.sendMessage('   '), isFalse);
      expect(vm.validationError, isNotNull);

      final tooLong = 'a' * (AiTutorViewModel.maxMessageLength + 1);
      expect(await vm.sendMessage(tooLong), isFalse);
      expect(vm.validationError, contains('500'));
    });
  });

  group('AiTutorScreen Widget Tests (CV-03, CV-04, CV-05, CV-06, CV-08)', () {
    testWidgets(
      'omits demo chips and fake online badge, supports STT editable text, TTS, and 429 retry',
      (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final repo = MockAiTutorRepository(
          initialMessages: const [
            ChatMessage(
              id: 1,
              role: ChatMessageRole.assistant,
              text: 'Welcome! What would you like to practice today?',
            ),
          ],
        );
        final speech = MockSpeechService(
          currentPermission: SpeechPermissionStatus.granted,
          simulatedTranscript: 'I want to order lunch',
          autoCompleteStt: true,
          autoCompleteTts: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AiTutorScreen(
              repository: repo,
              speechService: speech,
              useMockData: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify demo controls from Stitch mockup were removed.
        expect(find.text('Trực tuyến'), findsNothing);
        expect(find.text('Mặc định'), findsNothing);
        expect(find.text('Đang nghĩ'), findsNothing);

        // TTS playback on assistant reply.
        await tester.tap(find.text('Nghe phản hồi'));
        await tester.pumpAndSettle();
        expect(speech.speakCallCount, 1);

        // STT fills editable text field; user edits before sending.
        await tester.tap(find.byIcon(Icons.mic_none_rounded));
        await tester.pumpAndSettle();
        expect(find.text('I want to order lunch'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          'I want to order lunch, please.',
        );

        // Simulate upstream 503 failure -> must show retry and scripted fallback.
        repo.sendMessageError = const ApiException(
          statusCode: 503,
          message: 'Upstream unavailable',
        );
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Gửi tin nhắn thất bại'), findsOneWidget);
        expect(find.text('Thử gửi lại'), findsOneWidget);
        expect(find.text('Luyện theo kịch bản'), findsOneWidget);

        // Retry succeeds with same clientMessageId.
        repo.sendMessageError = null;
        await tester.tap(find.text('Thử gửi lại'));
        await tester.pumpAndSettle();

        expect(find.text('Gửi tin nhắn thất bại'), findsNothing);
        expect(find.text('I want to order lunch, please.'), findsOneWidget);
        expect(repo.receivedClientMessageIds.length, 2);
        expect(
          repo.receivedClientMessageIds[0],
          repo.receivedClientMessageIds[1],
        );
      },
    );
  });
}
