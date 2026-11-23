import 'package:flutter/widgets.dart';

/// Global keys for navigation.
final class RouterKey {
  const RouterKey._();

  /// The main [GlobalKey] for the [Navigator] widget.
  /// This key is used to identify the root navigator.
  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  // Navigator key for each branch in StatefullShellRoute
  static final homeNavigatorKey = GlobalKey<NavigatorState>();
  static final cameraNavigatorKey = GlobalKey<NavigatorState>();
  static final voiceNavigatorKey = GlobalKey<NavigatorState>();
  static final documentNavigatorKey = GlobalKey<NavigatorState>();
  static final conversatioNavigatorKey = GlobalKey<NavigatorState>();

  static final settingNavigatorKey = GlobalKey<NavigatorState>();
}
