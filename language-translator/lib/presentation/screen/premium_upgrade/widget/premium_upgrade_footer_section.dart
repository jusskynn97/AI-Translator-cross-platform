import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradeFooterSection extends StatelessWidget {
  const PremiumUpgradeFooterSection({
    super.key,
    this.isTablet = false,
    this.isLandscape = false,
  });

  final bool isTablet;
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: .center,
          crossAxisAlignment: .center,
          spacing: 4,
          runSpacing: 4,
          children: [
            _actionButtonText(
              context: context,
              text: context.l10n.premium_upgrade_button_restore,
              onPressed: context.read<PremiumUpgradeViewModel>().onRestore,
              isText: true,
            ),
            _actionButtonText(
              context: context,
              text: context.l10n.premium_upgrade_dot,
            ),
            _actionButtonText(
              context: context,
              text: context.l10n.premium_upgrade_button_terms,
              onPressed: () {
                context.read<PremiumUpgradeNavigator>().goToTerm();
              },
              isText: true,
            ),
            _actionButtonText(
              context: context,
              text: context.l10n.premium_upgrade_dot,
            ),
            _actionButtonText(
              context: context,
              text: context.l10n.premium_upgrade_button_privacy,
              onPressed: () {
                context.read<PremiumUpgradeNavigator>().goToPrivacy();
              },
              isText: true,
            ),
          ],
        ),
        RPadding(
          padding: const .symmetric(horizontal: 16),
          child: RText(
            context.l10n.premium_upgrade_desc_subscriptions,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(12, tablet: isLandscape ? 6 : 8),
              height: 19.5 / 12,
              letterSpacing: 0.24,
              color: AppColorsPalette.lavender300,
            ),
            textAlign: .center,
          ),
        ),
        const RSizedBox(height: 24),
      ],
    );
  }

  Widget _actionButtonText({
    required BuildContext context,
    required String text,
    VoidCallback? onPressed,
    bool isText = false,
  }) {
    return GestureDetector(
      onTap: onPressed,
      behavior: .opaque,
      child: RPadding(
        padding: .symmetric(
          horizontal: isText ? 12 : 0,
          vertical: isText ? 12 : 0,
        ),
        child: RText(
          text,
          style: AppTypography.regular.copyWith(
            fontSize: context.lp(14, tablet: isLandscape ? 8 : 10),
            height: 20 / 14,
            color: AppColorsPalette.gray500,
          ),
        ),
      ),
    );
  }
}
