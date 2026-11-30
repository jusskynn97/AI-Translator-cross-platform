import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class VoiceState extends BaseState {
  const VoiceState({
    super.status,
    super.errorMessage,
    this.isListening = false,
    this.actionStatus = .initial,
  });

  final bool isListening;
  final ActionStatus actionStatus;

  @override
  VoiceState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    bool? isListening,
    ActionStatus? actionStatus,
  }) {
    return VoiceState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      isListening: isListening ?? this.isListening,
      actionStatus: actionStatus ?? this.actionStatus,
    );
  }
}
