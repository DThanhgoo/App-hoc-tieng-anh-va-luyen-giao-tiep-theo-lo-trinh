import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/core/network/api_exception.dart';
import 'package:roadmap/core/routes/app_routes.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/auth_repository.dart';
import 'package:roadmap/features/auth/repositories/firebase_auth_repository.dart';
import 'package:roadmap/features/auth/services/firebase_auth_service.dart';
import 'package:roadmap/features/speech/speech.dart';
import 'package:roadmap/features/vocabulary/services/vocabulary_audio_playback.dart';
import 'package:roadmap/features/vocabulary/views/flashcards.dart';
import 'package:roadmap/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:roadmap/features/onboarding/views/onboarding_screen.dart';
import 'package:roadmap/features/lesson/views/lesson_screen.dart';
import 'package:roadmap/features/listening/views/listening_screen.dart';
import 'package:roadmap/features/progress/views/progress_screen.dart';
import 'package:roadmap/features/quiz/viewmodels/quiz_view_model.dart';
import 'package:roadmap/features/roadmap/models/learning_models.dart';
import 'package:roadmap/features/roadmap/repositories/learning_repository.dart';
import 'package:roadmap/features/roadmap/views/roadmap_screen.dart';

class TestFirebase extends Fake implements FirebaseAuthService {}

class MissingVocabularyAudio implements VocabularyAudioPlayback {
  @override
  Stream<bool> get playbackChanges => const Stream<bool>.empty();

  @override
  Future<bool> play(String word) async => false;

  @override
  Future<bool> stop() async => true;

  @override
  Future<void> dispose() async {}
}

class FakeApi extends Fake implements ApiClient {
  final responses = <String, dynamic>{};
  final calls = <String>[];
  Object? sent;
  @override
  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dynamic options,
  }) async {
    sent = data;
    return get(path);
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic options,
  }) async {
    calls.add(path);
    final value = responses[path];
    if (value is Exception) throw value;
    return value;
  }

  @override
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    dynamic options,
  }) async {
    sent = data;
    return get(path);
  }
}

class FakeAuth extends Fake implements AuthRepository {
  bool fail = false;
  String? saved;
  @override
  Future<UserProfile> updateLearningProfile({
    required String level,
    required String source,
    required int dailyGoalMinutes,
  }) async {
    if (fail) throw Exception();
    saved = '$source $level $dailyGoalMinutes';
    return UserProfile(
      id: 1,
      displayName: 'Test',
      email: '',
      level: level,
      dailyGoalMinutes: dailyGoalMinutes,
    );
  }
}

Json questions(int count) => {
  'items': List.generate(
    count,
    (i) => {
      'id': i + 1,
      'type': 'SINGLE_CHOICE',
      'prompt': 'Question $i',
      'options': [
        {'id': 1, 'text': 'Yes'},
        {'id': 2, 'text': 'No'},
      ],
    },
  ),
};
Json word(int id, String name, String meaning, String example) => {
  'id': id,
  'word': name,
  'meaningVi': meaning,
  'example': example,
};
Json summary(int id, String status) => {
  'id': id,
  'orderIndex': id,
  'title': 'Lesson $id',
  'status': status,
};
void main() {
  late FakeApi api;
  late FakeAuth auth;
  late LearningRepository repo;
  setUp(() {
    api = FakeApi();
    auth = FakeAuth();
    repo = LearningRepository(api);
    api.responses['/lessons/1'] = {
      'id': 1,
      'unitId': 1,
      'title': 'Travel',
      'level': 'A1',
      'hasListening': true,
      'hasQuiz': true,
      'grammarPoints': [],
      'vocabularies': [
        word(1, 'book', 'đặt phòng', 'Please book a room.'),
        word(2, 'hello', 'xin chào', 'Hello, Mai!'),
      ],
    };
  });
  Future<void> show(WidgetTester t, Widget screen) async {
    t.view.physicalSize = const Size(350, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      Provider<ApiClient>.value(
        value: api,
        child: ChangeNotifierProvider(
          create: (_) => AuthViewModel(auth),
          child: MaterialApp(
            home: screen,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    final found = text == 'Nghe phát âm'
        ? find.byTooltip(text)
        : find.text(text);
    await t.ensureVisible(found);
    await t.tap(found);
    await t.pumpAndSettle();
  }

  test('Từ thiếu nghĩa, trạng thái lạ và ID sai đều bị từ chối', () {
    expect(
      () => Vocabulary.fromJson(word(1, 'book', ' ', 'Read a book.')),
      throwsFormatException,
    );
    expect(
      () => LessonSummary.fromJson(summary(1, 'OPEN')),
      throwsFormatException,
    );
    expect(
      () => LessonSummary.fromJson(summary(0, 'AVAILABLE')),
      throwsFormatException,
    );
  });
  test('Đầu vào phải đủ 20 câu', () async {
    api.responses['/placement/questions'] = questions(19);
    await expectLater(repo.questions(null), throwsFormatException);
  });
  test('Giữ đáp án, chặn nộp thiếu và nộp trùng', () async {
    api.responses['/lessons/1/quiz'] = questions(2);
    final pending = Completer<Json>();
    api.responses['/lessons/1/attempts'] = pending.future;
    final vm = QuizViewModel(repo, await repo.questions(1), 1);
    vm.choose(2);
    vm.move(1);
    await vm.submit();
    expect(api.sent, isNull);
    vm.choose(1);
    vm.move(-1);
    expect(vm.answers[1], 2);
    final first = vm.submit();
    await vm.submit();
    expect(api.calls.where((p) => p.endsWith('attempts')), hasLength(1));
    expect(api.sent, {
      'answers': [
        {'questionId': 1, 'optionId': 2},
        {'questionId': 2, 'optionId': 1},
      ],
    });
    pending.complete({
      'attemptId': 1,
      'correctCount': 1,
      'totalQuestions': 2,
      'scorePercent': 50,
      'passed': false,
      'lessonCompleted': true,
      'unlockedLessonId': null,
    });
    await first;
    expect(vm.result!.passed, false);
    expect(vm.result!.completed, true);
    expect(vm.result!.nextId, isNull);
    vm.dispose();
  });
  testWidgets('Đề xuất từ máy chủ, giữ mục tiêu khi quay về', (t) async {
    api.responses['/placement/questions'] = questions(20);
    api.responses['/placement/attempts'] = {
      'attemptId': 1,
      'totalQuestions': 20,
      'correctCount': 10,
      'recommendedLevel': 'B1',
    };
    await show(t, const OnboardingScreen());
    await tap(t, '20 phút');
    await tap(t, 'Bắt đầu kiểm tra');
    for (int i = 0; i < 20; i++) {
      await tap(t, 'Yes');
      await tap(t, i == 19 ? 'Nộp bài' : 'Câu tiếp theo');
    }
    await tap(t, 'Xác nhận lộ trình');
    await tap(t, 'Xác nhận lộ trình');
    expect(auth.saved, 'PLACEMENT B1 20');
  });
  testWidgets('Tự chọn, lưu lỗi rồi thử lại', (t) async {
    auth.fail = true;
    await show(t, const OnboardingScreen());
    await t.drag(find.byType(ListView), const Offset(0, -500));
    await t.pumpAndSettle();
    await tap(t, 'A1');
    await tap(t, 'Xác nhận lộ trình');
    expect(auth.saved, isNull);
    expect(find.textContaining('Chưa lưu'), findsOneWidget);
    auth.fail = false;
    await tap(t, 'B1');
    await tap(t, 'Xác nhận lộ trình');
    expect(auth.saved, 'SELF_SELECTED B1 15');
  });
  testWidgets('Sắp xếp, khóa, quiz đạt và tải lại lộ trình', (t) async {
    final lessons = [summary(2, 'LOCKED'), summary(1, 'AVAILABLE')];
    api.responses['/roadmap'] = {
      'level': 'A1',
      'units': [
        {'id': 1, 'orderIndex': 1, 'title': 'Greetings', 'lessons': lessons},
      ],
    };
    api.responses['/lessons/1/quiz'] = questions(1);
    api.responses['/me/progress'] = {
      'level': 'A1',
      'completedLessons': 1,
      'totalLessons': 2,
      'completionPercent': 50,
    };
    api.responses['/lessons/1/attempts'] = {
      'attemptId': 2,
      'totalQuestions': 1,
      'correctCount': 1,
      'passed': true,
      'scorePercent': 100,
      'lessonCompleted': true,
      'unlockedLessonId': 2,
    };
    await show(t, const RoadmapScreen());
    expect(
      t.getTopLeft(find.text('Lesson 1')).dy,
      lessThan(t.getTopLeft(find.text('Lesson 2')).dy),
    );
    await tap(t, 'Lesson 2');
    expect(api.calls, ['/roadmap']);
    await tap(t, 'Lesson 1');
    await tap(t, 'Kiểm tra bài học');
    await tap(t, 'Yes');
    await tap(t, 'Nộp bài');
    expect(find.text('Học bài tiếp theo'), findsOneWidget);
    expect(find.text('Tiến độ A1 • 50%'), findsOneWidget);
    lessons[0] = summary(2, 'AVAILABLE');
    lessons[1] = summary(1, 'COMPLETED');
    await tap(t, 'Quay lại bài học');
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Bắt đầu bài học'), findsOneWidget);
  });
  testWidgets('Căn trái nội dung từ vựng với padding ngang 16dp', (t) async {
    await show(t, const LessonScreen(lessonId: 1));

    final card = find.byType(Card).first;
    final expectedLeft = t.getTopLeft(card).dx + 16;
    for (final text in [
      'book',
      'đặt phòng',
      'Please book a room.',
      'hello',
      'xin chào',
      'Hello, Mai!',
    ]) {
      final textFinder = find.text(text);
      expect(t.getTopLeft(textFinder).dx, closeTo(expectedLeft, 0.1));
      expect(t.widget<Text>(textFinder).textAlign, TextAlign.start);
    }
    expect(t.takeException(), isNull);
  });
  test('FirebaseAuthRepository gửi PUT và đồng bộ hồ sơ từ phản hồi', () async {
    api.responses['/me/learning-profile'] = {
      'id': 3,
      'displayName': 'Test',
      'email': '',
      'dailyGoalMinutes': 20,
      'level': 'A2',
    };
    final vm = AuthViewModel(
      FirebaseAuthRepository(authService: TestFirebase(), apiClient: api),
    );
    await vm.updateLearningProfile(
      level: 'A2',
      source: 'PLACEMENT',
      dailyGoalMinutes: 20,
    );
    expect(api.calls, ['/me/learning-profile']);
    expect(api.sent, {
      'level': 'A2',
      'source': 'PLACEMENT',
      'dailyGoalMinutes': 20,
    });
    expect(vm.currentUser?.level, 'A2');
    expect(vm.isAuthenticated, isTrue);
    vm.dispose();
  });
  testWidgets('Không có thẻ vẫn đóng được', (t) async {
    await show(t, const Flashcards([]));
    expect(find.text('Chưa có từ vựng'), findsOneWidget);
    expect(find.byType(CloseButton), findsOneWidget);
    expect(find.text('Nghe phát âm'), findsNothing);
  });
  testWidgets('Phát từ tiếng Anh, dừng, đổi thẻ, rời màn hình', (t) async {
    final speech = MockSpeechService(autoCompleteTts: false);
    final words = (await repo.lesson(1)).words;
    await show(
      t,
      Provider<SpeechService>.value(
        value: speech,
        child: Flashcards(words, audioPlayback: MissingVocabularyAudio()),
      ),
    );
    await tap(t, 'Chạm để lật thẻ');
    await tap(t, 'Nghe phát âm');
    expect(speech.lastSpokenText, 'book');
    expect(speech.lastSpokenLocale, 'en-US');
    await t.tap(find.byTooltip('Dừng phát âm'));
    await t.pumpAndSettle();
    expect(speech.isCurrentlySpeaking, isFalse);
    await tap(t, 'Nghe phát âm');
    await t.tap(find.byTooltip('Thẻ sau'));
    await t.pumpAndSettle();
    expect(speech.isCurrentlySpeaking, isFalse);
    await tap(t, 'Nghe phát âm');
    expect(speech.lastSpokenText, 'hello');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pumpAndSettle();
    expect(speech.isCurrentlySpeaking, isFalse);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    await tap(t, 'Nghe phát âm');
    expect(speech.isCurrentlySpeaking, isTrue);
    await t.pumpWidget(const SizedBox());
    expect(speech.isCurrentlySpeaking, isFalse);
    expect(speech.disposeCallCount, 0);
  });
  testWidgets('Thiếu engine vẫn lật thẻ được', (t) async {
    await show(t, Flashcards((await repo.lesson(1)).words));
    await tap(t, 'Nghe phát âm');
    expect(find.byType(SpeechErrorBanner), findsOneWidget);
    await tap(t, 'Chạm để lật thẻ');
    expect(find.text('đặt phòng'), findsOneWidget);
  });
  testWidgets('Chuyển mã bài khác 1 cho Listening', (t) async {
    api.responses['/lessons/37'] = {
      ...api.responses['/lessons/1'] as Json,
      'id': 37,
    };
    await show(t, const LessonScreen(lessonId: 37));
    await tap(t, 'Luyện nghe');
    expect(
      t.widget<ListeningScreen>(find.byType(ListeningScreen)).lessonId,
      37,
    );
    expect(api.calls, contains('/lessons/37/listening'));
  });
  testWidgets('Lật thẻ, đổi thẻ, luyện nghe đúng ID', (t) async {
    await show(t, const LessonScreen(lessonId: 1));
    await tap(t, 'Học thẻ từ vựng');
    await tap(t, 'Chạm để lật thẻ');
    expect(find.text('đặt phòng'), findsOneWidget);
    await t.tap(find.byTooltip('Thẻ sau'));
    await t.pumpAndSettle();
    expect(find.text('Thẻ 2/2'), findsOneWidget);
    await t.tap(find.byTooltip('Quay lại'));
    await t.pumpAndSettle();
    await tap(t, 'Luyện nghe');
    expect(t.widget<ListeningScreen>(find.byType(ListeningScreen)).lessonId, 1);
  });
  testWidgets('403 rồi tải lại bài không có từ', (t) async {
    final detail = api.responses['/lessons/1'];
    detail['vocabularies'] = [];
    api.responses['/lessons/1'] = const ApiException(
      statusCode: 403,
      message: 'private',
    );
    await show(t, const LessonScreen(lessonId: 1));
    expect(find.textContaining('đang khóa'), findsOneWidget);
    api.responses['/lessons/1'] = detail;
    await tap(t, 'Thử lại');
    expect(find.text('Chưa có từ vựng'), findsOneWidget);
  });
  testWidgets('Tiến độ trống và tải lại', (t) async {
    api.responses['/me/progress'] = {
      'level': 'A1',
      'completedLessons': 0,
      'totalLessons': 0,
      'completionPercent': 0,
    };
    await show(t, const ProgressScreen());
    expect(find.text('Chưa có bài học'), findsOneWidget);
    api.responses['/me/progress'] = {
      'level': 'A1',
      'completedLessons': 1,
      'totalLessons': 2,
      'completionPercent': 50,
    };
    await tap(t, 'Tải lại');
    expect(find.text('50% hoàn thành'), findsOneWidget);
  });
}
