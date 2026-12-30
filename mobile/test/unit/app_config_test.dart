import 'package:flutter_test/flutter_test.dart';
import 'package:roadmap/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('development config defaults to Android emulator API URL', () {
      expect(AppConfig.dev().apiBaseUrl, 'http://10.0.2.2:8080/api/v1');
    });

    test('production config requires HTTPS', () {
      expect(
        () => AppConfig.prod(apiBaseUrl: 'http://api.example.com/api/v1'),
        throwsArgumentError,
      );
    });
  });
}
