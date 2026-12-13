/// Build-time configuration bundled with the app. Use public values here.
final class NetworkConfiguration {
  const NetworkConfiguration._();

  static const apiUrl = String.fromEnvironment(
    'APP_BASE_URL',
    defaultValue: 'https://ai-translator-cross-platform.vercel.app/',
    // defaultValue: 'http://10.0.2.2:8000/',
  );
  static const appApiKey = String.fromEnvironment('APP_API_KEY');
  static const hubApiUrl = String.fromEnvironment('HUB_BASE_URL');
  static const hubApiKey = String.fromEnvironment('HUB_API_KEY');

  static const adsEnabled = bool.fromEnvironment('ENABLE_ADS');
  static const messagingProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'languagetranslator-68a4c',
  );
  static const messagingEnabled = bool.fromEnvironment('ENABLE_MESSAGING');
}
