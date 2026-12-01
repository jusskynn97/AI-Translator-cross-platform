import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class SettingState extends BaseState {
  const SettingState({
    super.status,
    super.errorMessage,
    this.voiceLabel,
    this.speedLabel,
  });

  /// Display label for the currently selected translation voice, e.g.
  /// "Aria (US)". `null` while it hasn't been resolved yet.
  final String? voiceLabel;

  /// Display label for the currently selected playback speed, e.g. "x1.00".
  /// `null` while it hasn't been resolved yet.
  final String? speedLabel;

  @override
  SettingState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    Nullable<String>? voiceLabel,
    Nullable<String>? speedLabel,
  }) {
    return SettingState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      voiceLabel: voiceLabel == null ? this.voiceLabel : voiceLabel.value,
      speedLabel: speedLabel == null ? this.speedLabel : speedLabel.value,
    );
  }
}
