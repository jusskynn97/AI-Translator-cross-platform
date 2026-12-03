import 'package:ai_language_translator/presentation/common/widget/banner_ad_widget.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/coming_soon_dialog_content.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/conversation/widget/how_it_work_panel.dart';
import 'package:ai_language_translator/presentation/screen/conversation/widget/introduction_panel.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class ConversationViewContent extends StatelessWidget {
  const ConversationViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return SingleChildScrollView(
      padding: const .only(left: 20, right: 20, top: 24, bottom: 40),
      child: Column(
        spacing: 32,
        children: [
          const BannerAdWidget(adSize: .banner),
          const IntroductionPanel(),
          const ChangeLanguageBar(isConversation: true),
          HowItWorkPanel(isLandscape: isLandscape),
          Column(
            spacing: 16,
            children: [
              CommonButton.filled(
                text: context.l10n.start_translating,
                leadingIcon: Image.asset(
                  AssetConstant.icon.startButtonWhite,
                  width: 16,
                ),
                iconSpacingFromText: 8,
                cornerRadius: 16,
                onPressed: () {
                  DialogUtility.showGeneralModal(
                    context: context,
                    cornerRadius: 24,
                    barrierDismissible: true,
                    transitionDuration: const Duration(milliseconds: 250),
                    child: ComingSoonDialogContent(
                      onClose: () {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                    ),
                  );
                },
                width: .infinity,
              ),
              Text(
                context.l10n.conversation_keep_open,
                style: AppTypography.regular.copyWith(
                  fontSize: 14,
                  height: 22.8 / 14,
                  color: AppColorsPalette.gray850,
                ),
              ),
              Container(
                width: .infinity,
                padding: const .symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: AppColorsPalette.white,
                  border: .all(width: 1, color: AppColorsPalette.gray250),
                  borderRadius: .circular(24),
                ),
                child: Row(
                  crossAxisAlignment: .start,
                  spacing: 16,
                  children: [
                    Padding(
                      padding: const .only(top: 2.0),
                      child: Image.asset(
                        AssetConstant.icon.information,
                        width: 19,
                        fit: .contain,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        context.l10n.conversation_best_result,
                        style: AppTypography.regular.copyWith(
                          fontSize: 14,
                          height: 22.8 / 14,
                          color: AppColorsPalette.gray850,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
