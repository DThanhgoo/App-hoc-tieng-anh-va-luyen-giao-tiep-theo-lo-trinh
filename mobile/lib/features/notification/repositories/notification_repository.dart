abstract interface class NotificationRepository {
  Future<void> registerDeviceToken(String token);
  Future<void> unregisterDeviceToken(String token);
}
