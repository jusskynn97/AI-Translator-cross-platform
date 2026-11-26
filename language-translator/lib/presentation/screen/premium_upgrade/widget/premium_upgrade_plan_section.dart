import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/card_plan.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/enumeration/plan_tier.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradePlanSection extends StatefulWidget {
  const PremiumUpgradePlanSection({
    super.key,
    this.isLandscape = false,
    this.isTablet = false,
  });

  final bool isLandscape;
  final bool isTablet;

  @override
  State<PremiumUpgradePlanSection> createState() =>
      _PremiumUpgradePlanSectionState();
}

class _PremiumUpgradePlanSectionState extends State<PremiumUpgradePlanSection> {
  /// Mock data
  PlanTier _selectedPlan = .annual;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: .infinity,
          child: Column(
            mainAxisSize: .max,
            crossAxisAlignment: widget.isLandscape ? .center : .start,
            children: [
              Text(
                context.l10n.premium_upgrade_choose_your_plan,
                style: AppTypography.semiBold.copyWith(
                  fontSize: context.lp(
                    context.sp(20),
                    tablet: widget.isLandscape ? context.sp(8) : context.sp(12),
                  ),
                  height: 1.4,
                  color: AppColorsPalette.slate900,
                ),
              ),
              const SizedBox(height: 16),
              if (widget.isTablet && !widget.isLandscape) ...[
                SizedBox(
                  width: .infinity,
                  child: Row(
                    mainAxisSize: .max,
                    children: [
                      Expanded(
                        child: CardPlan(
                          isLandscape: widget.isLandscape,
                          isSelected: _selectedPlan == .monthly,
                          isAnnual: false,
                          onPressed: () {
                            setState(() => _selectedPlan = .monthly);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CardPlan(
                          isLandscape: widget.isLandscape,
                          isSelected: _selectedPlan == .annual,
                          isAnnual: true,
                          onPressed: () {
                            setState(() => _selectedPlan = .annual);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                CardPlan(
                  isLandscape: widget.isLandscape,
                  isSelected: _selectedPlan == .monthly,
                  isAnnual: false,
                  onPressed: () {
                    setState(() => _selectedPlan = .monthly);
                  },
                ),
                const SizedBox(height: 12),
                CardPlan(
                  isLandscape: widget.isLandscape,
                  isSelected: _selectedPlan == .annual,
                  isAnnual: true,
                  onPressed: () {
                    setState(() => _selectedPlan = .annual);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: FractionallySizedBox(
            widthFactor: widget.isTablet && !widget.isLandscape ? 0.6 : 1.0,
            child: CommonButton.filled(
              onPressed: () {
                context.read<PremiumUpgradeNavigator>().goToMain();
              },
              cornerRadius: 16,
              text: context.l10n.premium_upgrade_button_upgrade_to_premium,
              textStyle: AppTypography.semiBold.copyWith(
                color: AppColorsPalette.white,
                fontSize: context.lp(16, tablet: widget.isLandscape ? 20 : 18),
                height: 1.25,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
