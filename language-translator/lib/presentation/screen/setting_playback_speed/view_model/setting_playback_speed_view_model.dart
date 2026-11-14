import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_state.dart';

@injectable
class SettingPlaybackSpeedViewModel
    extends BaseCubit<SettingPlaybackSpeedState> {
  SettingPlaybackSpeedViewModel()
    : super(const SettingPlaybackSpeedState(selectedSpeed: 1));

  void selectSpeed(double speed) {
    emit(state.copyWith(selectedSpeed: speed));
  }

  void saveSpeed() {
    emit(state.copyWith(status: .success));
  }
}
