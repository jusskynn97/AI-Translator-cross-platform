import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/speaker_type.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.speaker,
    required this.originalText,
    required this.translatedText,
    required this.targetLanguage,
    required this.onDevice,
  });

  /// The type of speaker (left or right) for the message bubble
  final SpeakerType speaker;

  /// The original text message to be displayed in the bubble
  final String originalText;

  /// The translated text message to be displayed in the bubble
  final String translatedText;
  final TranslationLanguage targetLanguage;
  final bool onDevice;

  /// Returns true if the speaker is of type SpeakerType.speakerLeft, indicating that the message bubble is for speaker A.
  bool get _isSpeakerA => speaker == .speakerLeft;

  @override
  Widget build(BuildContext context) {
    final avatarBgColor = _isSpeakerA
        ? AppColorsPalette.gray250
        : AppColorsPalette.blue800;
    final avatarTextColor = _isSpeakerA
        ? AppColorsPalette.blue800
        : AppColorsPalette.white;
    final speakerInitial = _isSpeakerA ? 'A' : 'B';

    return Padding(
      padding: const .only(bottom: 16),
      child: Column(
        crossAxisAlignment: _isSpeakerA ? .start : .end,
        children: [
          Row(
            mainAxisAlignment: _isSpeakerA ? .start : .end,
            crossAxisAlignment: .center,
            children: [
              // Display the avatar for speaker A on the left and speaker B on the right
              if (_isSpeakerA) ...[
                _buildAvatar(avatarBgColor, avatarTextColor, speakerInitial),
                const SizedBox(width: 12),
              ],
              // Display the speaker label (Speaker A or Speaker B) based on the speaker type
              Text(
                _isSpeakerA ? context.l10n.speaker_a : context.l10n.speaker_b,
                style: AppTypography.semiBold.copyWith(
                  fontSize: context.lp(14, tablet: 16),
                  letterSpacing: 0.6,
                  height: 20 / 14,
                  color: AppColorsPalette.slate900,
                ),
              ),
              // Display the avatar for speaker B on the right and speaker A on the left
              if (!_isSpeakerA) ...[
                const SizedBox(width: 12),
                _buildAvatar(avatarBgColor, avatarTextColor, speakerInitial),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Container(
            constraints: BoxConstraints(maxWidth: context.w(320)),
            padding: context.edgeInsets(all: 20),
            // The message bubble's background color and border styling based on the speaker type
            decoration: BoxDecoration(
              color: _isSpeakerA
                  ? AppColorsPalette.white
                  : AppColorsPalette.blue50,
              borderRadius: .circular(24),
              border: .all(
                width: 1,
                color: _isSpeakerA
                    ? AppColorsPalette.gray250
                    : AppColorsPalette.transparent,
              ),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, 2),
                  blurRadius: 3,
                  color: AppColorsPalette.black.withValues(alpha: 0.1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  originalText,
                  style: AppTypography.regular.copyWith(
                    fontSize: 18,
                    height: 22.5 / 18,
                    color: _isSpeakerA
                        ? AppColorsPalette.slate900
                        : AppColorsPalette.blue900,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  translatedText,
                  style: AppTypography.regular.copyWith(
                    fontSize: 18,
                    height: 28 / 18,
                    fontWeight: .w300,
                    fontStyle: .italic,
                    color: _isSpeakerA
                        ? AppColorsPalette.gray600.withValues(alpha: 0.6)
                        : AppColorsPalette.blue900.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 16),

                if (onDevice) const TranslationAttribution(),
                const Divider(height: 1, color: AppColorsPalette.gray250),
                const SizedBox(height: 8),
                // Action buttons (Listen and Copy) displayed at the bottom of the message bubble
                Row(
                  spacing: 16,
                  mainAxisAlignment: _isSpeakerA ? .start : .end,
                  children: [
                    CommonButton.outline(
                      onPressed: () async {
                        try {
                          await GetIt.I<TtsService>().speak(
                            translatedText,
                            language: targetLanguage,
                          );
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not play this translation.',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      height: 32,
                      padding: const .symmetric(horizontal: 8),
                      borderColor: AppColorsPalette.transparent,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.soundBlue,
                        width: 13,
                        height: 13,
                        fit: .contain,
                      ),
                      iconSpacingFromText: 6,
                      text: context.l10n.listen,
                      textStyle: AppTypography.regular.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        color: AppColorsPalette.blue800,
                      ),
                    ),
                    CommonButton.outline(
                      onPressed: () => Clipboard.setData(
                        ClipboardData(text: translatedText),
                      ),
                      height: 32,
                      padding: const .symmetric(horizontal: 8),
                      borderColor: AppColorsPalette.transparent,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.copyBlue,
                        width: 13,
                        height: 15,
                        fit: .contain,
                      ),
                      iconSpacingFromText: 6,
                      text: context.l10n.copy,
                      textStyle: AppTypography.regular.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        color: AppColorsPalette.blue800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(Color bgColor, Color textColor, String initial) {
    return Container(
      width: 44,
      height: 44,
      alignment: .center,
      decoration: BoxDecoration(color: bgColor, shape: .circle),
      child: Text(
        initial,
        style: AppTypography.bold.copyWith(fontSize: 16, color: textColor),
      ),
    );
  }
}
