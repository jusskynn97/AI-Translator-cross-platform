import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

class HomeState extends BaseState {
  const HomeState({
    super.status,
    super.errorMessage,
    this.inputText = '',
    this.shouldShowResult = false,
  });

  final String inputText;
  final bool shouldShowResult;

  @override
  HomeState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    String? inputText,
    bool? shouldShowResult,
  }) {
    return HomeState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      inputText: inputText ?? this.inputText,
      shouldShowResult: shouldShowResult ?? this.shouldShowResult,
    );
  }
}
