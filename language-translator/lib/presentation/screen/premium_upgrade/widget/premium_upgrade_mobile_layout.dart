import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_card_benefit.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_footer_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_plan_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_title_section.dart';
import 'package:flutter/widgets.dart';

class PremiumUpgradeMobileLayout extends StatelessWidget {
  const PremiumUpgradeMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: .center,
      children: [
        PremiumUpgradeTitleSection(),
        PremiumUpgradeCardBenefit(),
        SizedBox(height: 32),
        PremiumUpgradePlanSection(),
        PremiumUpgradeFooterSection(),
      ],
    );
  }
}
