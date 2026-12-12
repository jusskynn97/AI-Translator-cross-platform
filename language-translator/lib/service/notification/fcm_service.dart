import 'dart:convert';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:ai_language_translator/service/notification/fcm_helper.dart';
import 'package:ai_language_translator/service/notification/local_notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
/// Service for handling Firebase Cloud Messaging
class FcmService {
  FcmService();

  static bool get isAvailable =>
      NetworkConfiguration.messagingEnabled &&
      Firebase.apps.any(
        (app) =>
            app.name == '[DEFAULT]' &&
            app.options.projectId == NetworkConfiguration.messagingProjectId,
      );

  /// Stream of FCM token refreshes
  Stream<String> get onTokenRefresh =>
      FirebaseMessaging.instance.onTokenRefresh;

  /// Retrieves the current FCM token for the device
  Future<String?> getToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      return null;
    }
  }

  // Reference to local notifications service for displaying notifications
  LocalNotificationsService? _localNotificationsService;

  /// Initialize Firebase Messaging and sets up all message listeners
  Future<void> init() async {
    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    await FirebaseMessaging.instance.requestPermission();

    // Init local notifications service
    _localNotificationsService = LocalNotificationsService.instance();
    await _localNotificationsService?.init();

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Listen for messages when the app is in foreground
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Listen for notification firebase logintaps when the app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // Check for initial message that opened the app from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _onMessageOpenedApp(initialMessage);
    }
  }

  /// Handles messages received while the app is in the foreground
  void _onForegroundMessage(RemoteMessage message) {
    if (defaultTargetPlatform == .android) {
      final notificationData = message.notification;
      if (notificationData != null) {
        // Display a local notification using the service
        _localNotificationsService?.showNotification(
          notificationData.title,
          notificationData.body,
          jsonEncode(message.data),
        );
      }
    }
  }

  /// Handles notification taps when app is opened from the background or terminated state
  void _onMessageOpenedApp(RemoteMessage message) {
    FcmHelper.handleNotificationData(message.data);
  }
}
