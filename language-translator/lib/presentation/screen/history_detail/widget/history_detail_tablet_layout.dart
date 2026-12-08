import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_view_model.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/history_detail_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_action_buttons.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_source_card.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_target_card.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class HistoryDetailTabletLayout extends StatelessWidget {
  const HistoryDetailTabletLayout({super.key, required this.item});

  final HistoryItemModel item;

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _speak(String text, String languageName) {
    final tts = GetIt.instance<TtsService>();
    final lang = TranslationLanguage.fromNameOrCode(languageName);
    tts.speak(text, language: lang);
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const ChangeLanguageBar(),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: HistoryDetailSourceCard(
                language: item.sourceLanguage,
                text: item.sourceText,
                onCopy: () => _copyToClipboard(
                  context,
                  item.sourceText,
                  context.l10n.history_copied_source,
                ),
                onSpeak: () => _speak(item.sourceText, item.sourceLanguage),
              ),
            ),
            SizedBox(width: isLandscape ? 24.0 : 16.0),
            Expanded(
              child: HistoryDetailTargetCard(
                language: item.targetLanguage,
                text: item.targetText,
                onCopy: () => _copyToClipboard(
                  context,
                  item.targetText,
                  context.l10n.history_copied_target,
                ),
                onSpeak: () => _speak(item.targetText, item.targetLanguage),
              ),
            ),
          ],
        ),
        SizedBox(height: isLandscape ? 40 : 32),
        HistoryDetailActionButtons(
          onDelete: () async {
            await context.read<HistoryViewModel>().deleteItem(item.id);
            if (context.mounted) {
              context.read<HistoryDetailNavigator>().goBack();
            }
          },
          onBack: () => context.read<HistoryDetailNavigator>().goBack(),
        ),
      ],
    );
  }
}
