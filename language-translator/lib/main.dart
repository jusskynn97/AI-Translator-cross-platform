import 'package:ai_language_translator/application/app.dart';
import 'package:ai_language_translator/application/dependency_injection/dependency_injection.dart';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'dart:io';
import 'package:ai_language_translator/utility/enumeration/device_type.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    configureDependencies(),
    _configureDeviceSettings(),
    _initializeFirebase(),
  ]);
  runApp(const MyApp());
}

/// Configure device settings based on device type
Future<void> _configureDeviceSettings() async {
  if (DeviceType.isMobile) {
    // Lock portrait
    await SystemChrome.setPreferredOrientations([.portraitUp]);

    // Hide status bar & navigation bar
    await SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
  }
}

/// Initialize Firebase
Future<void> _initializeFirebase() async {
  if (!NetworkConfiguration.messagingEnabled) return;

  try {
    if (!Platform.isAndroid) return;
    final app = await Firebase.initializeApp();
    if (app.options.projectId != NetworkConfiguration.messagingProjectId) {
      debugPrint(
        'Messaging is disabled because the Firebase project does not match.',
      );
    }
  } on FirebaseException catch (error) {
    debugPrint('Firebase initialization failed (${error.code}).');
  } on UnsupportedError {
    debugPrint('Firebase messaging is unavailable on this platform.');
  }
}
