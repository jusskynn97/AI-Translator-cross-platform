import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_state.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@injectable
class SettingViewModel extends BaseCubit<SettingState> {
  /// [targetLanguage] is injected via GetIt's factory param (see
  /// `SettingPage`), read from `GlobalViewModel` at the UI layer, since view
  /// models must not depend on one another directly. Loading kicks off right
  /// here in the constructor instead of being chained on the view model
  /// after it's created.
  SettingViewModel(
    this._ttsService,
    this._settingsRepository,
    this._connectivityService,
    @factoryParam TranslationLanguage targetLanguage,
  ) : super(const SettingState()) {
    loadSpeechAudioLabels(targetLanguage);
  }

  final TtsService _ttsService;
  final ConnectivityService _connectivityService;
  final SettingsRepository _settingsRepository;

  // TODO: Move this text to StringConstant
  static const String _fallbackVoiceLabel = 'System default';

  /// Resolves and emits the display labels for the currently selected
  /// translation voice and playback speed. [targetLanguage] must be supplied
  /// by the caller (read from `GlobalViewModel` in the UI layer) since view
  /// models must not depend on one another directly. Call again after the
  /// user comes back from the Voice / Playback speed setting screens so the
  /// values shown here stay in sync with what they picked.
  Future<void> loadSpeechAudioLabels(TranslationLanguage targetLanguage) async {
    final speedLabel = await _resolveSpeedLabel();
    final voiceLabel = await _resolveVoiceLabel(targetLanguage);

    if (isClosed) return;

    emit(
      state.copyWith(
        status: .success,
        voiceLabel: Nullable(voiceLabel),
        speedLabel: Nullable(speedLabel),
      ),
    );
  }

  Future<String> _resolveSpeedLabel() async {
    final speedResult = await _settingsRepository.getPlaybackSpeed();
    final speed = speedResult is Success<double> ? speedResult.data : 1.0;
    return 'x${speed.toStringAsFixed(2)}';
  }

  Future<String> _resolveVoiceLabel(TranslationLanguage targetLanguage) async {
    final voiceId = await _connectivityService.isOnline
        ? await _ttsService.resolveOnlineVoiceId(targetLanguage)
        : await _ttsService.resolveOfflineVoiceId(targetLanguage);
    if (voiceId == null) return _fallbackVoiceLabel;

    final voices = await _connectivityService.isOnline
        ? await _ttsService.getOnlineVoices()
        : await _ttsService.getOfflineVoices();

    final matches = voices.where((VoiceSelectionItem v) => v.id == voiceId);
    if (matches.isEmpty) return _fallbackVoiceLabel;

    final voice = matches.first;
    return voice.countryCode.isNotEmpty
        ? '${voice.name} (${voice.countryCode})'
        : voice.name;
  }
}
