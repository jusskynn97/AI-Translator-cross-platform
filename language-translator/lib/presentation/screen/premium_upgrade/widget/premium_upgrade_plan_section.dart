import 'package:ai_language_translator/domain/model/subscription_plan.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/card_plan.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';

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
              _PlanListSection(
                isLandscape: widget.isLandscape,
                isTablet: widget.isTablet,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Center(
          child: FractionallySizedBox(
            widthFactor: widget.isTablet && !widget.isLandscape ? 0.6 : 1.0,
            child: CommonButton.filled(
              onPressed: () {
                context.read<PremiumUpgradeViewModel>().onProceedPayment();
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

class _PlanListSection extends StatelessWidget {
  const _PlanListSection({required this.isLandscape, required this.isTablet});

  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      PremiumUpgradeViewModel,
      PremiumUpgradeState,
      ({String? selectedPlanId, List<SubscriptionPlan> plans})
    >(
      key: key,
      selector: (state) => (
        selectedPlanId: state.selectedPlanId,
        plans: state.subscriptionPlans,
      ),
      builder: (context, data) {
        // Find plan from state
        final monthlyPlan = data.plans.firstWhereOrNull(
          (p) => p.type == .monthly,
        );
        final yearlyPlan = data.plans.firstWhereOrNull(
          (p) => p.type == .yearly,
        );

        final selectedPlan = data.plans.firstWhereOrNull(
          (p) => p.product.id == data.selectedPlanId,
        );

        final selectedType = selectedPlan?.type ?? .yearly;

        final monthlyCard = CardPlan(
          plan: monthlyPlan,
          isLandscape: isLandscape,
          isSelected: selectedType == .monthly,
          onPressed: () {
            context.read<PremiumUpgradeViewModel>().selectPlan(.monthly);
          },
        );

        final yearlyCard = CardPlan(
          plan: yearlyPlan,
          isLandscape: isLandscape,
          isSelected: selectedType == .yearly,
          onPressed: () {
            context.read<PremiumUpgradeViewModel>().selectPlan(.yearly);
          },
        );

        if (isTablet && !isLandscape) {
          return SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(child: monthlyCard),
                const SizedBox(width: 12),
                Expanded(child: yearlyCard),
              ],
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [monthlyCard, const SizedBox(height: 12), yearlyCard],
        );
      },
    );
  }
}
