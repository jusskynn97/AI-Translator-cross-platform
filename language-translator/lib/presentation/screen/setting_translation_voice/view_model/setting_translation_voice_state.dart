import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class SettingTranslationVoiceState extends BaseState {
  const SettingTranslationVoiceState({
    super.status,
    super.errorMessage,
    this.sourceLanguage,
    this.targetLanguage,
    this.sourceVoices = const [],
    this.targetVoices = const [],
    this.selectedSourceVoiceId,
    this.selectedTargetVoiceId,
    this.playingVoiceId,
    this.isOnline = true,
  });

  final TranslationLanguage? sourceLanguage;
  final TranslationLanguage? targetLanguage;
  final List<VoiceSelectionItem> sourceVoices;
  final List<VoiceSelectionItem> targetVoices;
  final String? selectedSourceVoiceId;
  final String? selectedTargetVoiceId;
  final String? playingVoiceId;
  final bool isOnline;

  @override
  SettingTranslationVoiceState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    Nullable<TranslationLanguage>? sourceLanguage,
    Nullable<TranslationLanguage>? targetLanguage,
    List<VoiceSelectionItem>? sourceVoices,
    List<VoiceSelectionItem>? targetVoices,
    Nullable<String>? selectedSourceVoiceId,
    Nullable<String>? selectedTargetVoiceId,
    Nullable<String>? playingVoiceId,
    bool? isOnline,
  }) {
    return SettingTranslationVoiceState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      sourceLanguage: sourceLanguage == null
          ? this.sourceLanguage
          : sourceLanguage.value,
      targetLanguage: targetLanguage == null
          ? this.targetLanguage
          : targetLanguage.value,
      sourceVoices: sourceVoices ?? this.sourceVoices,
      targetVoices: targetVoices ?? this.targetVoices,
      selectedSourceVoiceId: selectedSourceVoiceId == null
          ? this.selectedSourceVoiceId
          : selectedSourceVoiceId.value,
      selectedTargetVoiceId: selectedTargetVoiceId == null
          ? this.selectedTargetVoiceId
          : selectedTargetVoiceId.value,
      playingVoiceId: playingVoiceId == null
          ? this.playingVoiceId
          : playingVoiceId.value,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}
