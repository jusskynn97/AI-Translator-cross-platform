import 'package:ai_language_translator/application/app.dart';
import 'package:ai_language_translator/application/dependency_injection/dependency_injection.dart';
import 'package:ai_language_translator/service/firebase/firebase_options.dart';
import 'package:ai_language_translator/utility/enumeration/device_type.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    dotenv.load(fileName: '.env'),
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
  // TODO: Uncomment
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
