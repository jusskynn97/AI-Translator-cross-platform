import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_card_benefit.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_footer_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_plan_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_title_section.dart';
import 'package:flutter/widgets.dart';

class PremiumUpgradeTabletLayout extends StatelessWidget {
  const PremiumUpgradeTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    return Column(
      crossAxisAlignment: .center,
      children: [
        PremiumUpgradeTitleSection(isLandscape: isLandscape),
        if (isLandscape)
          Column(
            children: [
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: PremiumUpgradeCardBenefit(isLandscape: isLandscape),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: PremiumUpgradePlanSection(
                      isTablet: true,
                      isLandscape: isLandscape,
                    ),
                  ),
                ],
              ),
            ],
          )
        else ...[
          const SizedBox(height: 16),
          PremiumUpgradeCardBenefit(isLandscape: isLandscape),
          const SizedBox(height: 32),
          PremiumUpgradePlanSection(isTablet: true, isLandscape: isLandscape),
        ],
        const SizedBox(height: 32),
        PremiumUpgradeFooterSection(isTablet: true, isLandscape: isLandscape),
      ],
    );
  }
}
