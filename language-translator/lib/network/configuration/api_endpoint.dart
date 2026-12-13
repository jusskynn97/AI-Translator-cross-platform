import 'package:ai_language_translator/network/configuration/network_configuration.dart';

/// Providing base URL and all API endpoints.
final class ApiEndpoint {
  /// URL without version
  static String get rawUrl => NetworkConfiguration.apiUrl;

  /// Versioned URL supplied through Dart build definitions.
  static String get baseUrl => rawUrl.isEmpty ? '' : '$rawUrl/api/v1';

  static const String translationText = '/translations/text/';
  static const String translationOcr = '/translations/ocr/';
  static const String translationDocument = '/translations/document/';
  static const String authDevice = '/auth/device/';
  static const String authToken = '/auth/token/';
  static const String refreshToken = '/auth/refresh/';
  static const String translationReports = '/translations/reports/';
  static const String dictionaryLookup = '/dictionary/lookup/';
  static const String feedback = '/feedbacks/';
}

final class HubEndpoint {
  const HubEndpoint._();

  static String get baseUrl {
    final url = NetworkConfiguration.hubApiUrl;
    return url.isEmpty ? '' : '$url/api/v1';
  }

  static const String frequency = '/apps/frequency';
  static const String installs = '/installs';
  static const String ads = '/apps/ads';
  static const String adsEvent = '/apps/ads-event';
}
