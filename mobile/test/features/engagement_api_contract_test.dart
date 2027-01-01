import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/config/app_config.dart';
import 'package:roadmap/core/network/api_client.dart';
import 'package:roadmap/features/leaderboard/repositories/leaderboard_repository.dart';
import 'package:roadmap/features/notification/repositories/api_notification_repository.dart';
import 'package:roadmap/features/streak/repositories/streak_repository.dart';

void main() {
  test(
    'streak repository requests the authenticated server endpoint',
    () async {
      final request = await _requestFor(
        responseData: {
          'currentDays': 2,
          'longestDays': 5,
          'lastStudyDate': '2027-01-02',
        },
        invoke: (apiClient) => ApiStreakRepository(apiClient).fetchStreak(),
      );

      expect(request.method, 'GET');
      expect(request.uri.path, '/api/v1/me/streak');
    },
  );

  test('leaderboard repository requests server-ranked entries', () async {
    final request = await _requestFor(
      responseData: {
        'items': [
          {'rank': 1, 'displayName': 'Learner', 'points': 10},
        ],
      },
      invoke: (apiClient) => ApiLeaderboardRepository(apiClient).fetchEntries(),
    );

    expect(request.method, 'GET');
    expect(request.uri.path, '/api/v1/leaderboard');
  });

  test('device token CRUD uses the API contract payloads', () async {
    final requests = <RequestOptions>[];
    final apiClient = _apiClient(
      responseData: null,
      onRequest: (options) => requests.add(options),
    );
    final repository = ApiNotificationRepository(apiClient);

    await repository.registerDeviceToken('device-token-test');
    await repository.unregisterDeviceToken('device-token-test');

    expect(requests, hasLength(2));
    expect(requests[0].method, 'PUT');
    expect(requests[0].uri.path, '/api/v1/me/device-tokens');
    expect(requests[0].data, {
      'token': 'device-token-test',
      'platform': 'ANDROID',
    });
    expect(requests[1].method, 'DELETE');
    expect(requests[1].uri.path, '/api/v1/me/device-tokens');
    expect(requests[1].data, {'token': 'device-token-test'});
  });
}

Future<RequestOptions> _requestFor<T>({
  required Object? responseData,
  required Future<T> Function(ApiClient apiClient) invoke,
}) async {
  RequestOptions? captured;
  final apiClient = _apiClient(
    responseData: responseData,
    onRequest: (options) => captured = options,
  );
  await invoke(apiClient);
  return captured!;
}

ApiClient _apiClient({
  required Object? responseData,
  required void Function(RequestOptions) onRequest,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.example/api/v1'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        onRequest(options);
        handler.resolve(
          Response(
            requestOptions: options,
            data: responseData,
            statusCode: 200,
          ),
        );
      },
    ),
  );
  return ApiClient(config: AppConfig.dev(), customDio: dio);
}
