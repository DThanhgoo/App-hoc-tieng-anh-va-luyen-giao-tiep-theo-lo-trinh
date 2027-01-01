import '../../../core/network/api_client.dart';
import 'notification_repository.dart';

class ApiNotificationRepository implements NotificationRepository {
  final ApiClient _apiClient;

  ApiNotificationRepository(this._apiClient);

  @override
  Future<void> registerDeviceToken(String token) async {
    await _apiClient.put(
      '/me/device-tokens',
      data: {'token': token, 'platform': 'ANDROID'},
    );
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    await _apiClient.delete('/me/device-tokens', data: {'token': token});
  }
}
