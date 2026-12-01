import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/repository/feedback_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';

@injectable
class FeedbackViewModel extends BaseCubit<FeedbackState> {
  FeedbackViewModel(this._feedbackRepository) : super(const FeedbackState());

  final FeedbackRepository _feedbackRepository;

  void updateFeedback(String text) {
    emit(state.copyWith(feedbackText: text));
  }

  void updateEmail(String email) {
    emit(state.copyWith(emailText: email));
  }

  Future<void> submitFeedback() async {
    if (!state.canSubmit) return;
    await handleCallData(
      apiCall: _feedbackRepository.sendFeedback(
        content: state.feedbackText.trim(),
        email: state.emailText.trim(),
      ),
      onSuccess: (_) {
        emit(state.copyWith(status: .success));
      },
    );
  }
}
