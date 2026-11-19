import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class HomeState extends BaseState {
  const HomeState({
    super.status,
    super.errorMessage,
    this.actionStatus = .initial,
    this.inputText = '',
    this.targetText = '',
  });

  final ActionStatus actionStatus;
  final String inputText;
  final String targetText;

  @override
  HomeState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    ActionStatus? actionStatus,
    String? inputText,
    String? targetText,
  }) {
    return HomeState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      actionStatus: actionStatus ?? this.actionStatus,
      inputText: inputText ?? this.inputText,
      targetText: targetText ?? this.targetText,
    );
  }
}
