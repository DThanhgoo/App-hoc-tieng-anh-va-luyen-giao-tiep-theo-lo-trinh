import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/features/notification/models/notification_message.dart';
import 'package:roadmap/features/notification/models/notification_permission_status.dart';
import 'package:roadmap/features/notification/repositories/notification_repository.dart';
import 'package:roadmap/features/notification/services/notification_service.dart';
import 'package:roadmap/features/notification/viewmodels/notification_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeNotificationRepository repository;
  late _FakeNotificationService service;
  late String? userId;
  late NotificationViewModel viewModel;
  late Future<SharedPreferences> Function() loadPreferences;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    loadPreferences = SharedPreferences.getInstance;
    repository = _FakeNotificationRepository();
    service = _FakeNotificationService();
    userId = 'user-1';
    viewModel = NotificationViewModel(
      repository,
      service,
      () => userId,
      loadPreferences: () => loadPreferences(),
    );
  });

  tearDown(() {
    viewModel.dispose();
    return service.dispose();
  });

  test(
    'does not request permission or register without explicit opt-in',
    () async {
      await viewModel.onProfileSynced();

      expect(service.permissionRequests, 0);
      expect(repository.registeredTokens, isEmpty);
      expect(viewModel.isOptedIn, isFalse);
      expect(viewModel.isRegistered, isFalse);
    },
  );

  test('opt-in registers once, token refresh replaces old registration, opt-out deletes', () async {
    await viewModel.onProfileSynced();
    await viewModel.enableReminders();

    expect(viewModel.isRegistered, isTrue);
    expect(repository.registeredTokens, ['device-token-1']);

    service.emitToken('device-token-1');
    await Future<void>.delayed(Duration.zero);
    expect(repository.registeredTokens, ['device-token-1']);

    service.emitToken('device-token-2');
    await Future<void>.delayed(Duration.zero);
    expect(repository.registeredTokens, ['device-token-1', 'device-token-2']);
    expect(repository.removedTokens, ['device-token-1']);

    await viewModel.disableReminders();
    expect(viewModel.isRegistered, isFalse);
    expect(viewModel.isOptedIn, isFalse);
    expect(repository.removedTokens, ['device-token-1', 'device-token-2']);
  });

  test(
    'denied permission and unavailable API never report registration',
    () async {
      service.permission = NotificationPermissionStatus.denied;
      await viewModel.onProfileSynced();
      await viewModel.enableReminders();

      expect(viewModel.isRegistered, isFalse);
      expect(repository.registeredTokens, isEmpty);
      expect(service.permissionRequests, 1);

      service.permission = NotificationPermissionStatus.authorized;
      repository.registrationFailure = StateError('API unavailable');
      await viewModel.enableReminders();
      expect(viewModel.isRegistered, isFalse);
      expect(viewModel.errorMessage, isNotEmpty);

      repository.registrationFailure = null;
      await viewModel.retry();
      expect(viewModel.isRegistered, isTrue);
    },
  );

  test(
    'account switching removes the prior token and does not inherit consent',
    () async {
      await viewModel.onProfileSynced();
      await viewModel.enableReminders();
      await viewModel.prepareForAuthChange();

      userId = 'user-2';
      await viewModel.onProfileSynced();

      expect(repository.removedTokens, ['device-token-1']);
      expect(repository.registeredTokens, ['device-token-1']);
      expect(viewModel.isOptedIn, isFalse);
      expect(viewModel.isRegistered, isFalse);
    },
  );

  test(
    'account switch ignores token refresh until new consent is loaded',
    () async {
      await viewModel.onProfileSynced();
      await viewModel.enableReminders();
      await viewModel.prepareForAuthChange();

      final preferencesGate = Completer<SharedPreferences>();
      loadPreferences = () => preferencesGate.future;
      userId = 'user-2';
      final profileSync = viewModel.onProfileSynced();
      service.emitToken('device-token-2');
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.isProfileReady, isFalse);
      expect(viewModel.isOptedIn, isFalse);
      expect(repository.registeredTokens, ['device-token-1']);

      preferencesGate.complete(await SharedPreferences.getInstance());
      await profileSync;
      expect(viewModel.isProfileReady, isTrue);
      expect(viewModel.isOptedIn, isFalse);
      expect(viewModel.isRegistered, isFalse);
      expect(repository.registeredTokens, ['device-token-1']);
    },
  );

  test(
    'cleanup failures are surfaced but do not throw during auth change',
    () async {
      await viewModel.onProfileSynced();
      await viewModel.enableReminders();
      repository.unregistrationFailure = StateError('API unavailable');

      await expectLater(viewModel.prepareForAuthChange(), completes);

      expect(viewModel.isProfileReady, isFalse);
      expect(viewModel.needsCleanup, isTrue);
      expect(viewModel.errorMessage, isNotEmpty);
    },
  );

  test('opt-out during registration removes the late token', () async {
    repository.registrationStarted = Completer<void>();
    repository.registrationGate = Completer<void>();
    await viewModel.onProfileSynced();

    final enabling = viewModel.enableReminders();
    await repository.registrationStarted!.future;
    final disabling = viewModel.disableReminders();
    repository.registrationGate!.complete();
    await Future.wait([enabling, disabling]);

    expect(repository.registeredTokens, ['device-token-1']);
    expect(repository.removedTokens, ['device-token-1']);
    expect(viewModel.isOptedIn, isFalse);
    expect(viewModel.isRegistered, isFalse);
    expect(viewModel.needsCleanup, isFalse);
  });

  test(
    'logout waits for pending registration before switching accounts',
    () async {
      repository.registrationStarted = Completer<void>();
      repository.registrationGate = Completer<void>();
      await viewModel.onProfileSynced();

      final enabling = viewModel.enableReminders();
      await repository.registrationStarted!.future;
      final preparingLogout = viewModel.prepareForAuthChange();
      repository.registrationGate!.complete();
      await preparingLogout;

      userId = 'user-2';
      await viewModel.onProfileSynced();
      await enabling;

      expect(repository.registeredTokens, ['device-token-1']);
      expect(repository.removedTokens, ['device-token-1']);
      expect(viewModel.isProfileReady, isTrue);
      expect(viewModel.isOptedIn, isFalse);
      expect(viewModel.isRegistered, isFalse);
    },
  );

  test(
    'foreground notification content is exposed without logging payloads',
    () async {
      await viewModel.onProfileSynced();
      await viewModel.enableReminders();
      service.emitForeground(
        const NotificationMessage(title: 'Nhắc học', body: 'Tiếp tục bài học'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(
        viewModel.latestMessage?.displayText,
        'Nhắc học\nTiếp tục bài học',
      );
    },
  );

  test('foreground messages are ignored after opt-out and logout', () async {
    const message = NotificationMessage(
      title: 'Nhắc học',
      body: 'Tiếp tục bài học',
    );
    await viewModel.onProfileSynced();
    await viewModel.enableReminders();
    await viewModel.disableReminders();
    service.emitForeground(message);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.latestMessage, isNull);

    await viewModel.enableReminders();
    await viewModel.prepareForAuthChange();
    userId = null;
    service.emitForeground(message);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.latestMessage, isNull);

    userId = 'user-2';
    await viewModel.onProfileSynced();
    service.emitForeground(message);
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.latestMessage, isNull);
    expect(viewModel.isRegistered, isFalse);
  });
}

class _FakeNotificationRepository implements NotificationRepository {
  final List<String> registeredTokens = [];
  final List<String> removedTokens = [];
  Completer<void>? registrationStarted;
  Completer<void>? registrationGate;
  Object? registrationFailure;
  Object? unregistrationFailure;

  @override
  Future<void> registerDeviceToken(String token) async {
    final gate = registrationGate;
    if (gate != null) {
      final started = registrationStarted;
      if (started != null && !started.isCompleted) {
        started.complete();
      }
      await gate.future;
    }
    if (registrationFailure case final error?) throw error;
    registeredTokens.add(token);
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    if (unregistrationFailure case final error?) throw error;
    removedTokens.add(token);
  }
}

class _FakeNotificationService implements NotificationService {
  final StreamController<String> _tokenController =
      StreamController<String>.broadcast();
  final StreamController<NotificationMessage> _foregroundController =
      StreamController<NotificationMessage>.broadcast();
  final StreamController<NotificationMessage> _openedController =
      StreamController<NotificationMessage>.broadcast();

  NotificationPermissionStatus permission =
      NotificationPermissionStatus.authorized;
  int permissionRequests = 0;

  @override
  Stream<String> get onTokenRefresh => _tokenController.stream;

  @override
  Stream<NotificationMessage> get onForegroundMessage =>
      _foregroundController.stream;

  @override
  Stream<NotificationMessage> get onNotificationOpened =>
      _openedController.stream;

  @override
  Future<NotificationPermissionStatus> permissionStatus() async => permission;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    permissionRequests++;
    return permission;
  }

  @override
  Future<String?> getToken() async => 'device-token-1';

  @override
  Future<NotificationMessage?> getInitialMessage() async => null;

  @override
  Future<bool> openNotificationSettings() async => true;

  void emitToken(String token) => _tokenController.add(token);

  void emitForeground(NotificationMessage message) =>
      _foregroundController.add(message);

  Future<void> dispose() async {
    await _tokenController.close();
    await _foregroundController.close();
    await _openedController.close();
  }
}
