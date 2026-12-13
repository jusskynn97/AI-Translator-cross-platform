import 'package:ai_language_translator/utility/helper/result.dart';

abstract interface class FeedbackRepository {
  Future<Result<void>> sendFeedback({
    required String content,
    required String email,
    required String submissionKey,
  });
}
