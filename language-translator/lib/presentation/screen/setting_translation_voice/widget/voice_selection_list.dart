import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/voice_item_tile.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:flutter/material.dart';

class VoiceSelectionList extends StatelessWidget {
  const VoiceSelectionList({
    super.key,
    required this.title,
    required this.voices,
    required this.isSource,
  });

  /// Title of the voice selection list, e.g., "ENGLISH VOICES" or "VIETNAMESE VOICES"
  final String title;

  /// List of voices to display in the selection list
  final List<VoiceSelectionItem> voices;

  /// Whether this list is for the source language (true) or target language (false)
  final bool isSource;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .fromLTRB(4, 0, 4, 12),
          child: Text(
            title,
            style: AppTypography.semiBold.copyWith(
              fontSize: 12,
              height: 16 / 12,
              letterSpacing: 1.2,
              color: AppColorsPalette.gray600,
            ),
          ),
        ),
        Container(
          clipBehavior: .antiAlias,
          decoration: BoxDecoration(
            borderRadius: .circular(24),
            border: .all(color: AppColorsPalette.gray250, width: 1),
          ),
          child: Column(
            children: [
              for (int i = 0; i < voices.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColorsPalette.gray200,
                  ),
                VoiceItemTile(
                  voice: voices[i],
                  isFirst: i == 0,
                  isLast: i == voices.length - 1,
                  isSource: isSource,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
