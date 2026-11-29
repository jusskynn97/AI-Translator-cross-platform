import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/language_selector.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class ChangeLanguageBar extends StatelessWidget {
  const ChangeLanguageBar({super.key, this.isConversation = false});
  final bool isConversation;

  static const double _maxWidth = 500;

  @override
  Widget build(BuildContext context) {
    final double fontSize = context.lp(16, tablet: 18);

    // Same value used for the Container's width below, kept in a
    // variable so it can be passed down to LanguageSelector — the
    // overlay picker needs it to size itself to half the bar width.
    final double barWidth = context.w(360) > _maxWidth
        ? _maxWidth
        : context.w(360);

    return Container(
      width: barWidth,
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      height: context.h(!isConversation ? 50 : 90),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(isConversation ? 16 : 9999),
        border: .all(width: 1, color: AppColorsPalette.gray250),
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: .center,
              child: LanguageSelector(
                fontSize: fontSize,
                selectorType: .source,
                barWidth: barWidth,
                isConversation: isConversation,
                speaker: context.l10n.speaker_a,
              ),
            ),
          ),
          Material(
            color: AppColorsPalette.blue800,
            shape: const CircleBorder(),
            clipBehavior: .antiAlias,
            child: InkWell(
              onTap: () => context.read<TranslationViewModel>().swapLanguages(),
              child: Container(
                width: context.w(40),
                height: context.h(40),
                alignment: .center,
                child: Image.asset(
                  AssetConstant.icon.swapWhite,
                  width: context.w(24),
                  height: context.h(24),
                  fit: .contain,
                ),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: .center,
              child: LanguageSelector(
                fontSize: fontSize,
                selectorType: .target,
                barWidth: barWidth,
                isConversation: isConversation,
                speaker: context.l10n.speaker_b,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
