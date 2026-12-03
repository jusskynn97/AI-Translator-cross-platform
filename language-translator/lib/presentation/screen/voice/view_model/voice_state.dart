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
    this.recognizedText = '',
    this.soundLevel = 0.0,
    this.hasPermission = true,
  });

  final bool isListening;
  final ActionStatus actionStatus;
  final String recognizedText;
  final double soundLevel;
  final bool hasPermission;

  @override
  VoiceState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    bool? isListening,
    ActionStatus? actionStatus,
    String? recognizedText,
    double? soundLevel,
    bool? hasPermission,
  }) {
    return VoiceState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      isListening: isListening ?? this.isListening,
      actionStatus: actionStatus ?? this.actionStatus,
      recognizedText: recognizedText ?? this.recognizedText,
      soundLevel: soundLevel ?? this.soundLevel,
      hasPermission: hasPermission ?? this.hasPermission,
    );
  }
}
