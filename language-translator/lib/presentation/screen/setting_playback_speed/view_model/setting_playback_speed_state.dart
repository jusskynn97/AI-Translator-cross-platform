import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class SettingPlaybackSpeedState extends BaseState {
  const SettingPlaybackSpeedState({
    super.status,
    super.errorMessage,
    required this.selectedSpeed,
  });

  final double selectedSpeed;

  @override
  SettingPlaybackSpeedState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    double? selectedSpeed,
  }) {
    return SettingPlaybackSpeedState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      selectedSpeed: selectedSpeed ?? this.selectedSpeed,
    );
  }
}
