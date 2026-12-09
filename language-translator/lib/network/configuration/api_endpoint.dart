import 'package:ai_language_translator/network/configuration/network_configuration.dart';

/// Providing base URL and all API endpoints.
final class ApiEndpoint {
  /// URL without version
  static String get rawUrl => NetworkConfiguration.apiUrl;

  /// Full base URL loaded from `.env` + version
  static String get baseUrl => '${NetworkConfiguration.apiUrl}/api/v1';

  static const String translationText = '/translations/text/';
  static const String translationOcrBlocks = '/translations/ocr-blocks/';
  static const String authDevice = '/auth/device/';
  static const String authToken = '/auth/token/';
  static const String refreshToken = '/auth/refresh/';
  static const String feedback = '/feedbacks/';
}

final class HubEndpoint {
  const HubEndpoint._();

  static String get baseUrl => '${NetworkConfiguration.hubApiUrl}/api/v1';

  static const String frequency = '/apps/frequency';
  static const String installs = '/installs';
  static const String ads = '/apps/ads';
  static const String adsEvent = '/apps/ads-event';
}
