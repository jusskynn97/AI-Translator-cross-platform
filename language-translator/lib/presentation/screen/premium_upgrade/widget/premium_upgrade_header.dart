import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PremiumUpgradeHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const PremiumUpgradeHeader({super.key});

  @override
  Size get preferredSize => const .fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PremiumUpgradeViewModel, PremiumUpgradeState, bool>(
      selector: (state) => state.showCloseButton,
      builder: (context, showCloseButton) => CommonAppBar(
        title: context.l10n.premium_upgrade_title_app_bar,
        centerTitle: true,
        connectStatus: false,
        onTrailingPressed: () {
          context.read<GlobalViewModel>().showInterstitialAd(
            onDismiss: () => context.read<PremiumUpgradeNavigator>().goToHome(),
          );
        },
        trailingIcon: SizedBox(
          width: 32,
          child: Center(
            child: Image.asset(
              AssetConstant.icon.cancelGray,
              width: 16,
              fit: .contain,
            ),
          ),
        ),
      ),
    );
  }
}
