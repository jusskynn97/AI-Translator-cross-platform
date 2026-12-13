import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/presentation/screen/privacy/privacy_page.dart';
import 'package:ai_language_translator/presentation/screen/splash/splash_page.dart';
import 'package:ai_language_translator/presentation/screen/camera/camera_page.dart';
import 'package:ai_language_translator/presentation/screen/conversation/conversation_page.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/conversation_starting_page.dart';
import 'package:ai_language_translator/presentation/screen/documentation/documentation_page.dart';
import 'package:ai_language_translator/presentation/common/widget/setting_shell_content.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_page.dart';

import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/screen/history/history_page.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/history_detail_page.dart';
import 'package:ai_language_translator/presentation/screen/feedback/feedback_page.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_page.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_page.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/setting_offline_package_page.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/setting_playback_speed_page.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_page.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/setting_translation_voice_page.dart';
import 'package:ai_language_translator/presentation/screen/term/term_page.dart';
import 'package:ai_language_translator/presentation/screen/voice/voice_page.dart';
import 'package:ai_language_translator/presentation/screen/main/main_page.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/application/router/router_key.dart';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/document_preview_page.dart';
import 'package:ai_language_translator/presentation/screen/home/home_page.dart';

/// The application's central router for navigation.
/// Provides [GoRouter] configured with all main application routes.
final class AppRouter {
  AppRouter(this._globalViewModel);

  final GlobalViewModel _globalViewModel;

  /// Configured [GoRouter] instance.
  late final GoRouter router = GoRouter(
    initialLocation: RouterEndpoint.splash.path,
    navigatorKey: RouterKey.rootNavigatorKey,
    redirect: _routeRedirect,
    // List of available routes in the application.
    routes: <RouteBase>[
      _splash,
      _mainShell,
      _camera,
      _settingShell,
      _onboarding,
      _premiumUpgrade,
      _reportTranslationResult,
      _term,
      _privacy,
      _documentPreview,
    ],
  );

  String? _routeRedirect(BuildContext context, GoRouterState state) {
    final isOnboardingComplete = _globalViewModel.state.isOnboardingCompleted;
    final location = state.uri.path;

    final isSplash = location == RouterEndpoint.splash.path;
    final isOnboarding = location == RouterEndpoint.onboarding.path;
    final isPremiumUpgrade = location == RouterEndpoint.premiumUpgrade.path;
    final isTerm = location == RouterEndpoint.term.path;
    final isPrivacy = location == RouterEndpoint.privacy.path;

    if (isSplash) {
      return null;
    }

    // If onboarding not completed, only allow onboarding, premium upgrade, and terms/privacy
    if (!isOnboardingComplete &&
        !isOnboarding &&
        !isPremiumUpgrade &&
        !isTerm &&
        !isPrivacy) {
      return RouterEndpoint.onboarding.path;
    }

    // If onboarding is completed, redirect away from onboarding screen
    if (isOnboardingComplete && isOnboarding) {
      return RouterEndpoint.home.path;
    }

    return null;
  }

  StatefulShellRoute get _mainShell => StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        MainPage(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        navigatorKey: RouterKey.voiceNavigatorKey,
        routes: <RouteBase>[_voice],
      ),
      StatefulShellBranch(
        navigatorKey: RouterKey.homeNavigatorKey,
        routes: <RouteBase>[_home],
      ),
      StatefulShellBranch(
        navigatorKey: RouterKey.documentNavigatorKey,
        routes: <RouteBase>[_documentation],
      ),
      StatefulShellBranch(
        navigatorKey: RouterKey.conversatioNavigatorKey,
        routes: <RouteBase>[_conversation, _conversationStarting],
      ),
    ],
  );

  ShellRoute get _settingShell => ShellRoute(
    navigatorKey: RouterKey.settingNavigatorKey,
    builder: (context, state, child) => SettingShellContent(child: child),
    routes: <RouteBase>[
      _setting,
      _settingPlaybackSpeed,
      _settingTranslationVoice,
      _settingOfflinePackage,
      _history,
      _historyDetail,
      _feedback,
    ],
  );

  /// Route for the Splash screen.
  GoRoute get _splash => GoRoute(
    name: RouterEndpoint.splash.name,
    path: RouterEndpoint.splash.path,
    builder: (context, state) => const SplashPage(),
  );

  /// Route for the Home screen.
  GoRoute get _home => GoRoute(
    name: RouterEndpoint.home.name,
    path: RouterEndpoint.home.path,
    builder: (context, state) => const HomePage(),
  );

  /// Route for the camera screen.
  GoRoute get _camera => GoRoute(
    name: RouterEndpoint.camera.name,
    path: RouterEndpoint.camera.path,
    builder: (context, state) => const CameraPage(),
  );

  /// Route for the voice screen.
  GoRoute get _voice => GoRoute(
    name: RouterEndpoint.voice.name,
    path: RouterEndpoint.voice.path,
    // TODO: Update page
    builder: (context, state) => const VoicePage(),
  );

  /// Route for the documentation screen.
  GoRoute get _documentation => GoRoute(
    name: RouterEndpoint.documentation.name,
    path: RouterEndpoint.documentation.path,
    // TODO: Update page
    builder: (context, state) => const DocumentationPage(),
  );

  /// Route for the conversation screen.
  GoRoute get _conversation => GoRoute(
    name: RouterEndpoint.conversation.name,
    path: RouterEndpoint.conversation.path,
    // TODO: Update page
    builder: (context, state) => const ConversationPage(),
  );

  /// Route for the conversation screen.
  GoRoute get _conversationStarting => GoRoute(
    name: RouterEndpoint.conversationStarting.name,
    path: RouterEndpoint.conversationStarting.path,
    // TODO: Update page
    builder: (context, state) => const ConversationStartingPage(),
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
    builder: (context, state) => const SettingPage(),
  );

  GoRoute get _settingPlaybackSpeed => GoRoute(
    name: RouterEndpoint.settingPlaybackSpeed.name,
    path: RouterEndpoint.settingPlaybackSpeed.path,
    builder: (context, state) => const SettingPlaybackSpeedPage(),
  );

  GoRoute get _settingTranslationVoice => GoRoute(
    name: RouterEndpoint.settingTranslationVoice.name,
    path: RouterEndpoint.settingTranslationVoice.path,
    builder: (context, state) => const SettingTranslationVoicePage(),
  );

  GoRoute get _settingOfflinePackage => GoRoute(
    name: RouterEndpoint.settingOfflinePackage.name,
    path: RouterEndpoint.settingOfflinePackage.path,
    builder: (context, state) => const SettingOfflinePackagePage(),
  );

  GoRoute get _onboarding => GoRoute(
    name: RouterEndpoint.onboarding.name,
    path: RouterEndpoint.onboarding.path,
    builder: (context, state) => const OnboardingPage(),
  );

  GoRoute get _reportTranslationResult => GoRoute(
    name: RouterEndpoint.reportTranslationResult.name,
    path: RouterEndpoint.reportTranslationResult.path,
    redirect: (_, state) =>
        state.extra is ({String originalText, TranslationResult result})
        ? null
        : RouterEndpoint.home.path,
    builder: (context, state) => ReportTranslationResultPage(
      report: state.extra! as ({String originalText, TranslationResult result}),
    ),
  );

  /// Route for the History screen.
  GoRoute get _history => GoRoute(
    name: RouterEndpoint.history.name,
    path: RouterEndpoint.history.path,
    builder: (context, state) => const HistoryPage(),
  );

  /// Route for the History Detail screen.
  GoRoute get _historyDetail => GoRoute(
    name: RouterEndpoint.historyDetail.name,
    path: RouterEndpoint.historyDetail.path,
    redirect: (_, state) =>
        state.extra is HistoryItemModel ? null : RouterEndpoint.history.path,
    builder: (context, state) =>
        HistoryDetailPage(item: state.extra! as HistoryItemModel),
  );

  GoRoute get _term => GoRoute(
    name: RouterEndpoint.term.name,
    path: RouterEndpoint.term.path,
    builder: (context, state) => const TermPage(),
  );

  GoRoute get _privacy => GoRoute(
    name: RouterEndpoint.privacy.name,
    path: RouterEndpoint.privacy.path,
    builder: (context, state) => const PrivacyPage(),
  );

  GoRoute get _feedback => GoRoute(
    name: RouterEndpoint.feedback.name,
    path: RouterEndpoint.feedback.path,
    builder: (context, state) => const FeedbackPage(),
  );

  /// Route for the Document Preview screen.
  GoRoute get _documentPreview => GoRoute(
    name: RouterEndpoint.documentPreview.name,
    path: RouterEndpoint.documentPreview.path,
    builder: (context, state) {
      final file = state.extra as DocumentFile;
      return DocumentPreviewPage(file: file);
    },
  );
}
