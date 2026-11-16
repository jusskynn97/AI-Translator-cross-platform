import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_state.dart';

@injectable
class SettingTranslationVoiceViewModel
    extends BaseCubit<SettingTranslationVoiceState> {
  SettingTranslationVoiceViewModel()
    : super(const SettingTranslationVoiceState(selectedVoiceId: 'emma_uk'));

  void selectVoice(String voiceId) {
    emit(state.copyWith(selectedVoiceId: voiceId, status: .success));
  }

  void togglePlayPreview(String voiceId) {
    final isCurrentlyPlaying = state.playingVoiceId == voiceId;
    emit(
      state.copyWith(
        playingVoiceId: Nullable(isCurrentlyPlaying ? null : voiceId),
      ),
    );
    // TODO: Remove mock time and replace with real audio time
    Future.delayed(const Duration(milliseconds: 500), () {
      if (state.playingVoiceId == voiceId) {
        emit(state.copyWith(playingVoiceId: const Nullable(null)));
      }
    });
  }
}
