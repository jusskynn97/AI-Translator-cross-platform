/// Contains all navigation endpoints used throughout the app.
/// Use these constants when referencing route paths in navigation logic.
enum RouterEndpoint {
  splash(path: '/splash'),
  home(host: null, path: '/'),
  setting(path: '/setting'),
  settingPlaybackSpeed(path: '/setting-playback-speed'),
  settingTranslationVoice(path: '/setting-translation-voice'),
  settingOfflinePackage(path: '/setting-offline-package'),
  premiumUpgrade(path: '/premium-upgrade'),
  camera(path: '/camera'),
  voice(path: '/voice'),
  documentation(path: '/documentation'),
  conversation(path: '/conversation'),
  onboarding(path: '/onboarding'),
  conversationStarting(path: '/conversation-starting'),
  reportTranslationResult(path: '/report-translation-result'),
  history(path: '/history'),
  historyDetail(path: '/history-detail'),
  term(path: '/term'),
  privacy(path: '/privacy'),
  feedback(path: '/feedback'),
  documentPreview(path: '/document-preview');

  final String path;
  final String? host;

  const RouterEndpoint({this.host, required this.path});
}
