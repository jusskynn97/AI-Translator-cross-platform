import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';

@injectable
class FeedbackViewModel extends BaseCubit<FeedbackState> {
  FeedbackViewModel() : super(const FeedbackState());

  void updateFeedback(String text) {
    emit(state.copyWith(feedbackText: text));
  }

  void updateEmail(String email) {
    emit(state.copyWith(emailText: email));
  }

  Future<void> submitFeedback() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(status: .loading));
    await Future.delayed(const Duration(milliseconds: 500));
    emit(state.copyWith(status: .success));
  }
}
