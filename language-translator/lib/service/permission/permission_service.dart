import 'dart:developer';
import 'dart:io';

import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:ai_language_translator/service/notification/fcm_service.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Service for handling permission requests
@lazySingleton
class PermissionService {
  /// Request ATT with lifecycle-aware delays
  Future<void> requestATT() async {
    final status = await _currentATTStatus;
    if (status != .notDetermined) return;

    try {
      await AppTrackingTransparency.requestTrackingAuthorization();
    } catch (e) {
      log('ATT Request Error: $e');
    }
  }

  /// Request Firebase Notification permissions
  Future<NotificationSettings> requestNotification() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings;
  }

  /// Orchestrate permissions sequentially
  Future<void> requestAllPermissions() async {
    if (FcmService.isAvailable) {
      try {
        await requestNotification();
      } catch (error) {
        log('Notification permission request failed', error: error);
      }
    }

    if (Platform.isIOS && NetworkConfiguration.adsEnabled) {
      if (FcmService.isAvailable) {
        // Wait for iOS to dismiss the notification prompt before asking for ATT.
        await Future.delayed(const Duration(milliseconds: 500));
      }
      await requestATT();
    }
  }

  /// Retrieves the current ATT status
  Future<TrackingStatus> get _currentATTStatus async {
    try {
      return await AppTrackingTransparency.trackingAuthorizationStatus;
    } on PlatformException catch (e) {
      log('ATT Error: $e');
      return .notSupported;
    }
  }
}
