import 'package:ai_language_translator/utility/helper/result.dart';

abstract class AppTrackingRepository {
  /// Send install event.
  Future<Result<void>> sendInstallEvent({String? fcmToken});
}
