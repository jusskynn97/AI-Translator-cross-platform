import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_state.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VoiceItemTile extends StatelessWidget {
  const VoiceItemTile({
    super.key,
    required this.voice,
    required this.isFirst,
    required this.isLast,
    required this.isSource,
  });

  /// The voice selection item represented by this tile
  final VoiceSelectionItem voice;

  /// Indicates whether this tile is the first item in the list, used for styling purposes
  final bool isFirst;

  /// Indicates whether this tile is the last item in the list, used for styling purposes
  final bool isLast;

  /// Whether this is for the source language
  final bool isSource;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      SettingTranslationVoiceViewModel,
      SettingTranslationVoiceState,
      (String?, String?, String?)
    >(
      selector: (state) => (
        state.selectedSourceVoiceId,
        state.selectedTargetVoiceId,
        state.playingVoiceId,
      ),
      builder: (context, data) {
        final (selectedSourceVoiceId, selectedTargetVoiceId, playingVoiceId) =
            data;
        final isSelected = isSource
            ? selectedSourceVoiceId == voice.id
            : selectedTargetVoiceId == voice.id;
        final isPlayingTest = playingVoiceId == voice.id;

        return InkWell(
          borderRadius: .vertical(
            top: .circular(isFirst ? 24 : 0),
            bottom: .circular(isLast ? 24 : 0),
          ),
          onTap: () {
            if (isSource) {
              context
                  .read<SettingTranslationVoiceViewModel>()
                  .selectSourceVoice(voice.id);
            } else {
              context
                  .read<SettingTranslationVoiceViewModel>()
                  .selectTargetVoice(voice.id);
            }
          },
          child: Container(
            padding: const .symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColorsPalette.blue50.withValues(alpha: 0.3)
                  : AppColorsPalette.white,
              borderRadius: .vertical(
                top: .circular(isFirst ? 24 : 0),
                bottom: .circular(isLast ? 24 : 0),
              ),
            ),
            child: Row(
              children: [
                Image.asset(
                  AssetConstant.icon.voicePerson,
                  width: 22,
                  height: 18,
                ),
                const SizedBox(width: 16),
                // Voice name and gender
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${voice.name} (${voice.countryCode})',
                        style: AppTypography.semiBold.copyWith(
                          fontSize: 16,
                          height: 24 / 16,
                          color: isSelected
                              ? AppColorsPalette.blue800
                              : AppColorsPalette.slate900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        voice.gender == .female
                            ? context.l10n.setting_voice_female
                            : context.l10n.setting_voice_male,
                        style: AppTypography.regular.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          color: isSelected
                              ? AppColorsPalette.blue800
                              : AppColorsPalette.gray600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Play preview button
                CommonButton.outline(
                  width: 30,
                  height: 30,
                  padding: .zero,
                  borderColor: AppColorsPalette.transparent,
                  borderWidth: 0,
                  leadingIcon: !isPlayingTest
                      ? Image.asset(
                          AssetConstant.icon.startButtonBlue,
                          width: 20,
                        )
                      : Image.asset(
                          AssetConstant.icon.startButtonGray,
                          width: 20,
                        ),
                  onPressed: () {
                    context
                        .read<SettingTranslationVoiceViewModel>()
                        .togglePlayPreview(voice.id);
                  },
                ),
                const SizedBox(width: 0),

                // Show a tick icon if this voice is selected, otherwise show nothing
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isSelected ? 1 : 0,
                  child: isSelected
                      ? Padding(
                          padding: const .only(left: 16),
                          child: Image.asset(
                            AssetConstant.icon.tickBlue,
                            width: 16,
                            height: 12,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
