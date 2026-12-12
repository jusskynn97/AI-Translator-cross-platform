import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/repository/feedback_repository.dart';
import 'package:ai_language_translator/network/data_source/feedback_data_source.dart';
import 'package:ai_language_translator/network/dto/request/feedback_request_dto.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

@LazySingleton(as: FeedbackRepository)
class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._feedbackDataSource);

  final FeedbackDataSource _feedbackDataSource;

  @override
  Future<Result<void>> sendFeedback({
    required String content,
    required String email,
    required String submissionKey,
  }) async {
    try {
      await _feedbackDataSource.sendFeedback(
        request: FeedbackRequestDto(content: content, email: email),
        submissionKey: submissionKey,
      );
      return const .success(null);
    } catch (e) {
      return .error(e);
    }
  }
}
