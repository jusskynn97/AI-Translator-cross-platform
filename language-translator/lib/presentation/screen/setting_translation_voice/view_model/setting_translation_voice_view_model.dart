import 'dart:async';

import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_state.dart';

@injectable
class SettingTranslationVoiceViewModel
    extends BaseCubit<SettingTranslationVoiceState> {
  /// [sourceLanguage]/[targetLanguage] are injected via GetIt's factory
  /// params (see `SettingTranslationVoicePage`), read from `GlobalViewModel`
  /// at the UI layer, since view models must not depend on one another
  /// directly. Loading kicks off right here in the constructor instead of
  /// being chained on the view model after it's created.
  SettingTranslationVoiceViewModel(
    this._ttsService,
    this._settingsRepository,
    this._connectivityService,
    @factoryParam TranslationLanguage? sourceLanguage,
    @factoryParam TranslationLanguage targetLanguage,
  ) : super(const SettingTranslationVoiceState()) {
    _init(sourceLanguage: sourceLanguage, targetLanguage: targetLanguage);
  }

  final TtsService _ttsService;
  final ConnectivityService _connectivityService;
  final SettingsRepository _settingsRepository;

  Future<void> _init({
    required TranslationLanguage? sourceLanguage,
    required TranslationLanguage targetLanguage,
  }) async {
    emit(state.copyWith(status: .loading));

    final sourceLang = sourceLanguage;
    final targetLang = targetLanguage;

    emit(
      state.copyWith(
        sourceLanguage: Nullable(sourceLang),
        targetLanguage: Nullable(targetLang),
        isOnline: await _connectivityService.isOnline,
      ),
    );

    final voices = await _connectivityService.isOnline
        ? await _ttsService.getOnlineVoices()
        : await _ttsService.getOfflineVoices();

    final sourceVoices = sourceLang != null
        ? voices.where((v) => v.language == sourceLang).toList()
        : const <VoiceSelectionItem>[];

    final targetVoices = voices.where((v) => v.language == targetLang).toList();

    // Resolve the selected voice for each language: if the user has never
    // picked one yet, this defaults to (and persists) the first available
    // voice for that language.
    String? selectedSourceVoiceId;
    if (sourceLang != null) {
      selectedSourceVoiceId = await _connectivityService.isOnline
          ? await _ttsService.resolveOnlineVoiceId(sourceLang)
          : await _ttsService.resolveOfflineVoiceId(sourceLang);
    }

    final selectedTargetVoiceId = await _connectivityService.isOnline
        ? await _ttsService.resolveOnlineVoiceId(targetLang)
        : await _ttsService.resolveOfflineVoiceId(targetLang);

    emit(
      state.copyWith(
        sourceVoices: sourceVoices,
        targetVoices: targetVoices,
        isOnline: await _connectivityService.isOnline,
        sourceLanguage: Nullable(sourceLang),
        targetLanguage: Nullable(targetLang),
        selectedSourceVoiceId: Nullable(selectedSourceVoiceId),
        selectedTargetVoiceId: Nullable(selectedTargetVoiceId),
        status: .success,
      ),
    );
  }

  Future<void> selectSourceVoice(String voiceId) async {
    final lang = state.sourceLanguage;
    if (lang == null) return;

    if (state.isOnline) {
      await _settingsRepository.saveOnlineVoiceId(lang, voiceId);
      unawaited(_ttsService.installVoiceIfMissingOnline(lang));
    } else {
      await _settingsRepository.saveOfflineVoiceId(lang, voiceId);
    }
    emit(state.copyWith(selectedSourceVoiceId: Nullable(voiceId)));
  }

  Future<void> selectTargetVoice(String voiceId) async {
    final lang = state.targetLanguage;
    if (lang == null) return;

    if (state.isOnline) {
      await _settingsRepository.saveOnlineVoiceId(lang, voiceId);
      unawaited(_ttsService.installVoiceIfMissingOnline(lang));
    } else {
      await _settingsRepository.saveOfflineVoiceId(lang, voiceId);
    }
    emit(state.copyWith(selectedTargetVoiceId: Nullable(voiceId)));
  }

  Future<void> togglePlayPreview(String voiceId) async {
    final isCurrentlyPlaying = state.playingVoiceId == voiceId;

    if (isCurrentlyPlaying) {
      await _ttsService.stop();
      emit(state.copyWith(playingVoiceId: const Nullable(null)));
    } else {
      emit(state.copyWith(playingVoiceId: Nullable(voiceId)));
      await _ttsService.previewVoice(voiceId, isOnline: state.isOnline);
      // Wait for completion ideally, but for now we just clear it after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (state.playingVoiceId == voiceId) {
          emit(state.copyWith(playingVoiceId: const Nullable(null)));
        }
      });
    }
  }
}
