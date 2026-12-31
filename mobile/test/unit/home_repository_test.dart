import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/core/network/auth_interceptor.dart';
import 'package:roadmap/features/auth/models/user_profile.dart';
import 'package:roadmap/features/auth/repositories/stub_auth_repository.dart';
import 'package:roadmap/features/home/repositories/api_home_repository.dart';

void main() {
  test(
    'loads authenticated profile, progress and first available lesson',
    () async {
      final adapter = _HomeAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'))
        ..httpClientAdapter = adapter
        ..interceptors.add(
          AuthInterceptor(tokenSupplier: () async => 'test-id-token'),
        );
      final apiClient = ApiClient(
        config: AppConfig.dev(),
        tokenSupplier: () async => 'test-id-token',
        customDio: dio,
      );
      final repository = ApiHomeRepository(
        authRepository: StubAuthRepository(
          initialUser: const UserProfile(
            id: 8,
            displayName: 'Test Learner',
            email: 'test@example.com',
            level: 'A2',
            dailyGoalMinutes: 20,
          ),
        ),
        apiClient: apiClient,
      );

      final dashboard = await repository.fetchDashboard();

      expect(dashboard.user.displayName, 'Test Learner');
      expect(dashboard.progress.completedLessons, 2);
      expect(dashboard.progress.totalLessons, 5);
      expect(dashboard.progress.completionPercent, 40);
      expect(dashboard.currentLesson?.id, 12);
      expect(dashboard.currentLesson?.unitOrderIndex, 2);
      expect(adapter.paths, containsAll(['/me/progress', '/roadmap']));
      expect(
        adapter.authorizationHeaders,
        everyElement('Bearer test-id-token'),
      );
    },
  );
}

class _HomeAdapter implements HttpClientAdapter {
  final List<String> paths = [];
  final List<String?> authorizationHeaders = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    authorizationHeaders.add(options.headers['Authorization'] as String?);
    final response = switch (options.path) {
      '/me/progress' => {
        'level': 'A2',
        'completedLessons': 2,
        'totalLessons': 5,
        'completionPercent': 40,
      },
      '/roadmap' => {
        'level': 'A2',
        'units': [
          {
            'id': 1,
            'title': 'Unit one',
            'orderIndex': 1,
            'lessons': [
              {
                'id': 9,
                'title': 'Locked lesson',
                'orderIndex': 1,
                'status': 'LOCKED',
              },
            ],
          },
          {
            'id': 2,
            'title': 'Unit two',
            'orderIndex': 2,
            'lessons': [
              {
                'id': 12,
                'title': 'Available lesson',
                'orderIndex': 3,
                'status': 'AVAILABLE',
              },
            ],
          },
        ],
      },
      _ => <String, Object>{},
    };
    return ResponseBody.fromString(
      jsonEncode(response),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
