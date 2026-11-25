import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_state.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlaybackSpeedSelector extends StatelessWidget {
  const PlaybackSpeedSelector({super.key});

  /// List of available playback speeds for selection
  static const List<double> _speeds = [0.75, 1.0, 1.25, 1.5];

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(24),
        border: .all(width: 1, color: AppColorsPalette.gray250),
      ),
      child: ClipRRect(
        borderRadius: .circular(24),
        child:
            BlocSelector<
              SettingPlaybackSpeedViewModel,
              SettingPlaybackSpeedState,
              double
            >(
              selector: (state) => state.selectedSpeed,
              builder: (context, selectedSpeed) {
                // Build a column of speed options, each represented as a selectable tile
                return Column(
                  mainAxisSize: .min,
                  children: List.generate(_speeds.length, (index) {
                    final speed = _speeds[index];
                    final isSelected = speed == selectedSpeed;
                    final showDivider = index < _speeds.length - 1;
                    return Material(
                      color: AppColorsPalette.transparent,
                      child: InkWell(
                        onTap: () => context
                            .read<SettingPlaybackSpeedViewModel>()
                            .selectSpeed(speed),
                        child: Container(
                          padding: const .symmetric(
                            horizontal: 16,
                            vertical: 20,
                          ),
                          decoration: BoxDecoration(
                            border: showDivider
                                ? const Border(
                                    bottom: BorderSide(
                                      color: AppColorsPalette.gray250,
                                      width: 1,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  // Display the speed value with one or two decimal places
                                  '${speed.toStringAsFixed(speed.truncateToDouble() == speed ? 1 : 2)}x',
                                  style: !isSelected
                                      ? AppTypography.regular.copyWith(
                                          fontSize: 16,
                                          height: 20 / 16,
                                          color: AppColorsPalette.slate900,
                                        )
                                      : AppTypography.semiBold.copyWith(
                                          fontSize: 16,
                                          height: 20 / 16,
                                          color: AppColorsPalette.blue800,
                                        ),
                                ),
                              ),
                              if (isSelected)
                                Image.asset(
                                  AssetConstant.icon.tickBlue,
                                  width: 16,
                                  height: 12,
                                  fit: .contain,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
      ),
    );
  }
}
