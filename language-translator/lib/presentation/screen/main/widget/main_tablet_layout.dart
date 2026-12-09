import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/coming_soon_dialog_content.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/pro_feature_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/main/main_navigator.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MainTabletLayout extends StatelessWidget {
  const MainTabletLayout({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    if (!isLandscape) {
      return Scaffold(
        body: navigationShell,
        appBar: CommonAppBar(
          title: context.l10n.app_title,
          logo: Image.asset(AssetConstant.image.logo, width: 32),
          logoSpacingFromTitle: 4,
          centerTitle: false,
          connectStatus: true,
          trailingIcon: Image.asset(AssetConstant.icon.settingGray, width: 20),
          onTrailingPressed: () {
            context.read<MainNavigator>().goToSetting();
          },
        ),
        extendBody: true,
        bottomNavigationBar: BottomNavBar(
          currentIndex: navigationShell.currentIndex + 1,
          onTap: (index) => _onNavItemTap(context, index),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavRail(
            currentIndex: navigationShell.currentIndex + 1,
            onTap: (index) => _onNavItemTap(context, index),
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  void _onNavItemTap(BuildContext context, int index) {
    if (index == 0) {
      context.read<MainNavigator>().goToCamera();
      return;
    }

    final branchIndex = index - 1;
    context.read<MainNavigator>().goToBranch(navigationShell, branchIndex);

    if (index == 3 && !context.read<GlobalViewModel>().isPro) {
      DialogUtility.showGeneralModal(
        context: context,
        cornerRadius: 24,
        barrierDismissible: true,
        transitionDuration: const Duration(milliseconds: 250),
        child: ProFeatureDialogContent(
          onUpgrade: () {
            Navigator.of(context, rootNavigator: true).pop();
            context.read<MainNavigator>().goToPremiumUpgrade();
          },
          onCancel: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      );
    } else if (index == 4 || index == 1) {
      DialogUtility.showGeneralModal(
        context: context,
        cornerRadius: 24,
        barrierDismissible: true,
        transitionDuration: const Duration(milliseconds: 250),
        child: ComingSoonDialogContent(
          onClose: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      );
    }
  }
}
