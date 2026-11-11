import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_page.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/application/router/router_key.dart';
import 'package:ai_language_translator/presentation/screen/home/home_page.dart';

/// The application's central router for navigation.
/// Provides [GoRouter] configured with all main application routes.
final class AppRouter {
  /// Configured [GoRouter] instance.
  late final GoRouter router = GoRouter(
    initialLocation: RouterEndpoint.home.path,
    navigatorKey: RouterKey.rootNavigatorKey,
    // List of available routes in the application.
    routes: <RouteBase>[_home, _setting, _onboarding, _premiumUpgrade],
  );

  /// Route for the Home screen.
  GoRoute get _home => GoRoute(
    name: RouterEndpoint.home.name,
    path: RouterEndpoint.home.path,
    builder: (context, state) => const HomePage(),
  );

  /// Route for the Premium Upgrade screen.
  GoRoute get _premiumUpgrade => GoRoute(
    name: RouterEndpoint.premiumUpgrade.name,
    path: RouterEndpoint.premiumUpgrade.path,
    builder: (context, state) => const PremiumUpgradePage(),
  );

  GoRoute get _setting => GoRoute(
    name: RouterEndpoint.setting.name,
    path: RouterEndpoint.setting.path,
    builder: (context, state) =>
        // TODO: Replace with setting page
        const Scaffold(body: Center(child: Text('Setting'))),
  );

  GoRoute get _onboarding => GoRoute(
    name: RouterEndpoint.onboarding.name,
    path: RouterEndpoint.onboarding.path,
    builder: (context, state) => const OnboardingPage(),
  );
}
