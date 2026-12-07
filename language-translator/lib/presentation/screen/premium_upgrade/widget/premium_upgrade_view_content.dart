import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/paywall_loading_overlay.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_header.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_tablet_layout.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradeViewContent extends StatelessWidget {
  const PremiumUpgradeViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MultiBlocListener(
          listeners: [
            BlocListener<PremiumUpgradeViewModel, PremiumUpgradeState>(
              listener: (context, state) {
                final l10n = context.l10n;

                if (state.isPurchaseSuccess) {
                  ToastUtility.show(
                    context,
                    l10n.premium_upgrade_payment_success,
                  );
                  context.read<GlobalViewModel>().updateAccountType(.pro);
                  context.read<PremiumUpgradeNavigator>().goToHome();
                } else if (state.isRestoreSuccess) {
                  ToastUtility.show(
                    context,
                    l10n.premium_upgrade_restore_success,
                  );
                  context.read<GlobalViewModel>().updateAccountType(.pro);
                  context.read<PremiumUpgradeNavigator>().goToHome();
                } else if (state.isRestoreFailure) {
                  ToastUtility.show(
                    context,
                    l10n.premium_upgrade_restore_fail,
                    isErrorMessage: true,
                  );
                } else if (state.isFailure) {
                  ToastUtility.show(
                    context,
                    l10n.premium_upgrade_payment_fail,
                    isErrorMessage: true,
                  );
                }
              },
              listenWhen: (previous, current) {
                return (!previous.isPurchaseSuccess &&
                        current.isPurchaseSuccess) ||
                    (!previous.isRestoreSuccess && current.isRestoreSuccess) ||
                    (!previous.isRestoreFailure && current.isRestoreFailure) ||
                    (current.status == .failure &&
                        previous.isPurchaseLoading &&
                        !current.isPurchaseLoading) ||
                    (current.status == .failure && previous.status != .failure);
              },
            ),
          ],
          child: Scaffold(
            appBar: const PremiumUpgradeHeader(),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: context.edgeInsets(horizontal: 20, top: 24),
                child: ResponsiveBuilder(
                  xs: (_) => const PremiumUpgradeMobileLayout(),
                  md: (_) => const PremiumUpgradeTabletLayout(),
                ),
              ),
            ),
          ),
        ),
        BlocSelector<PremiumUpgradeViewModel, PremiumUpgradeState, bool>(
          selector: (state) =>
              state.isPurchaseLoading || state.isRestoreLoading,
          builder: (context, isLoading) {
            if (!isLoading) return const SizedBox.shrink();
            return const PaywallLoadingOverlay();
          },
        ),
      ],
    );
  }
}
