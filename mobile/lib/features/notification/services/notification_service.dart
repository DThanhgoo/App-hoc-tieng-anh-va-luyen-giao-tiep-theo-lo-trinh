import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/notification_message.dart';
import '../models/notification_permission_status.dart';

abstract interface class NotificationService {
  Future<NotificationPermissionStatus> permissionStatus();
  Future<NotificationPermissionStatus> requestPermission();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Stream<NotificationMessage> get onForegroundMessage;
  Stream<NotificationMessage> get onNotificationOpened;
  Future<NotificationMessage?> getInitialMessage();
  Future<bool> openNotificationSettings();
}

class FirebaseNotificationService implements NotificationService {
  final FirebaseMessaging _messaging;

  FirebaseNotificationService(this._messaging);

  @override
  Future<NotificationPermissionStatus> permissionStatus() async => _mapStatus(
    (await _messaging.getNotificationSettings()).authorizationStatus,
  );

  @override
  Future<NotificationPermissionStatus> requestPermission() async =>
      _mapStatus((await _messaging.requestPermission()).authorizationStatus);

  @override
  // The backend contract accepts FCM tokens, not Firebase Installation IDs.
  // ignore: deprecated_member_use
  Future<String?> getToken() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  @override
  Stream<NotificationMessage> get onForegroundMessage =>
      FirebaseMessaging.onMessage.map(_toNotificationMessage);

  @override
  Stream<NotificationMessage> get onNotificationOpened =>
      FirebaseMessaging.onMessageOpenedApp.map(_toNotificationMessage);

  @override
  Future<NotificationMessage?> getInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _toNotificationMessage(message);
  }

  @override
  Future<bool> openNotificationSettings() => openAppSettings();

  NotificationPermissionStatus _mapStatus(
    AuthorizationStatus status,
  ) => switch (status) {
    AuthorizationStatus.authorized => NotificationPermissionStatus.authorized,
    AuthorizationStatus.provisional => NotificationPermissionStatus.provisional,
    AuthorizationStatus.denied => NotificationPermissionStatus.denied,
    AuthorizationStatus.deniedPermanently =>
      NotificationPermissionStatus.deniedPermanently,
    AuthorizationStatus.notDetermined =>
      NotificationPermissionStatus.notDetermined,
  };

  NotificationMessage _toNotificationMessage(RemoteMessage message) =>
      NotificationMessage(
        title: message.notification?.title,
        body: message.notification?.body,
      );
}
