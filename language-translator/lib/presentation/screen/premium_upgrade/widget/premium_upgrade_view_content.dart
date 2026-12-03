import 'dart:async';

import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_tablet_layout.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradeViewContent extends StatefulWidget {
  const PremiumUpgradeViewContent({super.key});

  @override
  State<PremiumUpgradeViewContent> createState() =>
      _PremiumUpgradeViewContentState();
}

class _PremiumUpgradeViewContentState extends State<PremiumUpgradeViewContent> {
  bool _showCloseButton = false;
  Timer? _closeButtonTimer;

  @override
  void initState() {
    super.initState();
    _closeButtonTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _showCloseButton = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _closeButtonTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.premium_upgrade_title_app_bar,
        centerTitle: true,
        connectStatus: false,
        onTrailingPressed: _showCloseButton
            ? () {
                context.read<GlobalViewModel>().showInterstitialAd(
                  onDismiss: () =>
                      context.read<PremiumUpgradeNavigator>().goToHome(),
                );
              }
            : null,
        trailingIcon: _showCloseButton
            ? SizedBox(
                width: 32,
                child: Center(
                  child: Image.asset(
                    AssetConstant.icon.cancelGray,
                    width: 16,
                    fit: .contain,
                  ),
                ),
              )
            : null,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: context.edgeInsets(left: 20, top: 24, right: 20, bottom: 0),
          child: ResponsiveBuilder(
            xs: (_) => const PremiumUpgradeMobileLayout(),
            md: (_) => const PremiumUpgradeTabletLayout(),
          ),
        ),
      ),
    );
  }
}
