import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    return FractionallySizedBox(
      widthFactor: isTablet
          ? isLandscape
                ? 0.5
                : 0.62
          : 1.0,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              _actionButtonText(
                context: context,
                text: context.l10n.premium_upgrade_button_restore,
                onPressed: () {},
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
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: Text(
              context.l10n.premium_upgrade_desc_subscriptions,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(12, tablet: isLandscape ? 16 : 14),
                height: 19.5 / 12,
                letterSpacing: 0.24,
                color: AppColorsPalette.lavender300,
              ),
              textAlign: .center,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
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
      child: Padding(
        padding: .symmetric(
          horizontal: isText ? 16 : 0,
          vertical: isText ? 24 : 0,
        ),
        child: FittedBox(
          fit: .scaleDown,
          child: Text(
            text,
            style: AppTypography.regular.copyWith(
              fontSize: context.lp(
                14,
                tablet: isLandscape ? 18 : 15,
                smallMobile: 10,
              ),
              height: 20 / 14,
              color: AppColorsPalette.gray500,
            ),
          ),
        ),
      ),
    );
  }
}
