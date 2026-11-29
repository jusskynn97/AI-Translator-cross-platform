import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

class OnboardingState extends BaseState {
  const OnboardingState({
    super.status = .initial,
    super.errorMessage,
    this.authentication,
  });

  final AuthResponseDto? authentication;

  @override
  OnboardingState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    Nullable<AuthResponseDto>? authentication,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      authentication: authentication != null
          ? authentication.value
          : this.authentication,
    );
  }
}
