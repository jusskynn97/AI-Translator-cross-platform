import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_state.dart';

@injectable
class SettingPlaybackSpeedViewModel
    extends BaseCubit<SettingPlaybackSpeedState> {
  SettingPlaybackSpeedViewModel(this._settingsRepository, this._ttsService)
    : super(const SettingPlaybackSpeedState(selectedSpeed: 1.0)) {
    _init();
  }

  final SettingsRepository _settingsRepository;
  final TtsService _ttsService;

  Future<void> _init() async {
    await handleCallData(
      apiCall: _settingsRepository.getPlaybackSpeed(),
      onSuccess: (speed) {
        emit(state.copyWith(selectedSpeed: speed));
      },
    );
  }

  void selectSpeed(double speed) {
    emit(state.copyWith(selectedSpeed: speed));
  }

  Future<void> saveSpeed() async {
    await handleCallData(
      apiCall: _settingsRepository.savePlaybackSpeed(state.selectedSpeed),
      onSuccess: (_) {
        emit(state.copyWith(status: .success));
      },
    );
  }

  Future<void> previewSpeed() async {
    await _ttsService.speak(
      'This is a playback speed test.',
      language: .english,
      previewSpeed: state.selectedSpeed,
    );
  }
}
