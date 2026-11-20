import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class FeedbackState extends BaseState {
  const FeedbackState({
    super.status,
    super.errorMessage,
    this.feedbackText = '',
    this.emailText = '',
  });

  final String feedbackText;
  final String emailText;

  bool get canSubmit =>
      feedbackText.trim().isNotEmpty && emailText.trim().isNotEmpty;

  @override
  FeedbackState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    String? feedbackText,
    String? emailText,
  }) {
    return FeedbackState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      feedbackText: feedbackText ?? this.feedbackText,
      emailText: emailText ?? this.emailText,
    );
  }
}
