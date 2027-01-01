import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/core/network/api_exception.dart';
import 'package:roadmap/core/theme/app_theme.dart';
import 'package:roadmap/features/listening/models/listening_models.dart';
import 'package:roadmap/features/listening/repositories/mock_listening_repository.dart';
import 'package:roadmap/features/listening/repositories/remote_listening_repository.dart';
import 'package:roadmap/features/listening/viewmodels/listening_viewmodel.dart';
import 'package:roadmap/features/listening/views/listening_screen.dart';
import 'package:roadmap/features/speech/speech.dart';

class _ListeningAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == '/lessons/5/listening') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'id': 10,
              'type': 'SINGLE_CHOICE',
              'prompt': 'What does he drink?',
              'spokenText': 'He drinks green tea every morning.',
              'options': [
                {'id': 101, 'text': 'Coffee'},
                {'id': 102, 'text': 'Green tea'},
              ],
            },
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (options.path == '/lessons/5/listening-attempts') {
      return ResponseBody.fromString(
        jsonEncode({
          'attemptId': 99,
          'correctCount': 1,
          'totalQuestions': 1,
          'scorePercent': 100,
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
  group('RemoteListeningRepository (API Contract)', () {
    test(
      'loads listening questions and submits answers matching contract',
      () async {
        final adapter = _ListeningAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080/api/v1'))
          ..httpClientAdapter = adapter;
        final apiClient = ApiClient(config: AppConfig.dev(), customDio: dio);
        final repo = RemoteListeningRepository(apiClient: apiClient);

        final questions = await repo.getListeningQuestions(5);
        expect(questions.length, 1);
        expect(
          questions.first.spokenText,
          'He drinks green tea every morning.',
        );

        final result = await repo.submitListeningAttempt(5, const [
          ListeningAnswerSubmission(questionId: 10, optionId: 102),
        ]);
        expect(result.attemptId, 99);
        expect(result.scorePercent, 100);
        expect(adapter.requests.last.path, '/lessons/5/listening-attempts');
        expect(adapter.requests.last.data, {
          'answers': [
            {'questionId': 10, 'optionId': 102},
          ],
        });
      },
    );
  });

  group('ListeningViewModel (CV-07)', () {
    test('requires all answers before submit and preserves selections on submit error', () async {
      final repo = MockListeningRepository(
        submitError: const ApiException(
          statusCode: 500,
          message: 'Lỗi máy chủ khi chấm điểm.',
        ),
      );
      final vm = ListeningViewModel(repository: repo, lessonId: 1);
      await vm.loadQuestions();

      expect(vm.allQuestionsAnswered, isFalse);
      expect(await vm.submitAnswers(), isFalse);

      vm.selectOption(501, 5002);
      vm.selectOption(502, 5007);
      vm.selectOption(503, 5011);
      expect(vm.allQuestionsAnswered, isTrue);

      final ok = await vm.submitAnswers();
      expect(ok, isFalse);
      expect(vm.submitErrorMessage, 'Lỗi máy chủ khi chấm điểm.');
      expect(vm.selectedOptionFor(501), 5002);
    });
  });

  group('ListeningScreen Widget Tests (CV-07)', () {
    testWidgets(
      'hides spokenText before submit, plays TTS, submits and shows server score',
      (tester) async {
        const singleQuestion = [
          ListeningQuestion(
            id: 701,
            type: 'SINGLE_CHOICE',
            prompt: 'What does the customer order?',
            spokenText: 'I would like an iced latte and a chocolate croissant.',
            options: [
              ListeningOption(id: 7001, text: 'A hot green tea'),
              ListeningOption(
                id: 7002,
                text: 'An iced latte and a chocolate croissant',
              ),
            ],
          ),
        ];
        final repo = MockListeningRepository(
          questions: singleQuestion,
          correctOptionIds: const {701: 7002},
        );
        final speech = MockSpeechService(autoCompleteTts: true);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: ListeningScreen(
              lessonId: 3,
              repository: repo,
              speechService: speech,
              useMockData: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Must NOT leak spokenText or hardcoded 0:08 before submit.
        expect(
          find.textContaining(
            'I would like an iced latte and a chocolate croissant.',
          ),
          findsNothing,
        );
        expect(find.text('0:08'), findsNothing);

        // Play spokenText via TTS.
        await tester.tap(find.byIcon(Icons.play_arrow_rounded));
        await tester.pumpAndSettle();
        expect(speech.speakCallCount, 1);
        expect(
          speech.lastSpokenText,
          'I would like an iced latte and a chocolate croissant.',
        );

        // Select option and submit.
        await tester.tap(find.text('An iced latte and a chocolate croissant'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Nộp đáp án'));
        await tester.pumpAndSettle();

        expect(find.text('Kết quả luyện nghe'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('Đúng: 1/1'), findsOneWidget);
      },
    );

    testWidgets('degrades gracefully when TTS is unavailable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ListeningScreen(
            lessonId: 2,
            repository: MockListeningRepository(),
            speechService: const UnavailableSpeechService(),
            useMockData: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Chưa thể phát giọng đọc tiếng Anh'),
        findsOneWidget,
      );
    });
  });
}
