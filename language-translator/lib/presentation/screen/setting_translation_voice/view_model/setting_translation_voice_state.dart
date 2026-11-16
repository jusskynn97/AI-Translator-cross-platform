import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class SettingTranslationVoiceState extends BaseState {
  const SettingTranslationVoiceState({
    super.status,
    super.errorMessage,
    required this.selectedVoiceId,
    this.playingVoiceId,
  });

  final String selectedVoiceId;
  final String? playingVoiceId;

  @override
  SettingTranslationVoiceState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    String? selectedVoiceId,
    Nullable<String>? playingVoiceId,
  }) {
    return SettingTranslationVoiceState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      selectedVoiceId: selectedVoiceId ?? this.selectedVoiceId,
      playingVoiceId: playingVoiceId == null
          ? this.playingVoiceId
          : playingVoiceId.value,
    );
  }
}
