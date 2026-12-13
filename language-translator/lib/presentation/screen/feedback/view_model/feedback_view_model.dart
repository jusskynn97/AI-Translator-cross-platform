import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/repository/feedback_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';

@injectable
class FeedbackViewModel extends BaseCubit<FeedbackState> {
  FeedbackViewModel(this._feedbackRepository) : super(const FeedbackState());

  final FeedbackRepository _feedbackRepository;
  ({String content, String email})? _lastSubmission;
  String? _submissionKey;

  void updateFeedback(String text) {
    emit(state.copyWith(feedbackText: text));
  }

  void updateEmail(String email) {
    emit(state.copyWith(emailText: email));
  }

  Future<void> submitFeedback() async {
    if (!state.canSubmit || state.isLoading || state.isSuccess) return;
    final submission = (
      content: state.feedbackText.trim(),
      email: state.emailText.trim(),
    );
    if (submission != _lastSubmission) {
      _lastSubmission = submission;
      final random = Random.secure();
      _submissionKey = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    }

    await handleCallData(
      apiCall: _feedbackRepository.sendFeedback(
        content: submission.content,
        email: submission.email,
        submissionKey: _submissionKey!,
      ),
      onSuccess: (_) {
        if (isClosed) return;
        emit(state.copyWith(status: .success));
      },
      onError: (error, message, _) {
        if (isClosed) return;
        emitError(message ?? '');
      },
    );
  }
}
