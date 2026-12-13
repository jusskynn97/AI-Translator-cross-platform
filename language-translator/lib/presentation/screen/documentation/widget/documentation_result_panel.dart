import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'package:ai_language_translator/presentation/screen/documentation/documentation_navigator.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/services.dart';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class DocumentationResultPanel extends StatelessWidget {
  const DocumentationResultPanel({
    super.key,
    required this.language,
    required this.translatedText,
    this.file,
    this.translatedFile,
    this.onDevice = false,
  });

  /// The language of the translated text
  final String language;

  /// The translated text to be displayed in the panel
  final String translatedText;

  /// The document file to preview
  final DocumentFile? file;
  final DocumentFile? translatedFile;
  final bool onDevice;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          // Header section with language label and action buttons
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 5),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                // Language label
                Text(
                  language.toUpperCase(),
                  style: AppTypography.bold.copyWith(
                    fontSize: context.lp(12, tablet: 14),
                    height: 16 / 12,
                    color: AppColorsPalette.slate900,
                  ),
                ),
                // Action buttons (play sound and three dots)
                Row(
                  children: [
                    CommonButton.outline(
                      width: 30,
                      height: 30,
                      padding: .zero,
                      borderColor: AppColorsPalette.transparent,
                      borderWidth: 0,
                      leadingIcon: Image.asset(
                        AssetConstant.icon.soundGray,
                        width: 15,
                      ),
                      onPressed: () async {
                        try {
                          final tts = GetIt.I<TtsService>();
                          final lang = TranslationLanguage.fromNameOrCode(
                            language,
                          );
                          await tts.speak(translatedText, language: lang);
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
                    ),
                    if (translatedFile case final translated?)
                      IconButton(
                        icon: const Icon(Icons.open_in_new),
                        tooltip: context.l10n.documentation_open_translated,
                        onPressed: () async {
                          await GetIt.I<DocumentationNavigator>()
                              .goToDocumentPreview(translated);
                        },
                      )
                    else if (file case final selected?)
                      IconButton(
                        icon: const Icon(Icons.open_in_new),
                        tooltip: context.l10n.documentation_open_external,
                        onPressed: () => GetIt.I<DocumentService>()
                            .openWithSystemViewer(selected.path),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: AppColorsPalette.gray100, height: 1),

          // Content section with preview and copy button
          Padding(
            padding: const .symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                SelectableText(translatedText),
                if (onDevice) const TranslationAttribution(),
                // Copy button to copy the translated text to clipboard
                CommonButton.outline(
                  text: context.l10n.copy,
                  iconSpacingFromText: 6,
                  textStyle: AppTypography.medium.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppColorsPalette.blue800,
                  ),
                  padding: const .symmetric(vertical: 6, horizontal: 16),
                  height: 34,
                  borderColor: AppColorsPalette.blue800,
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: translatedText)),
                  cornerRadius: 9999,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.copyBlue,
                    width: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
