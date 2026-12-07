import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/coming_soon_dialog_content.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/pro_feature_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/main/main_navigator.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MainMobileLayout extends StatefulWidget {
  const MainMobileLayout({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainMobileLayout> createState() => _MainMobileLayoutState();
}

class _MainMobileLayoutState extends State<MainMobileLayout>
    with SingleTickerProviderStateMixin {
  final _mainScaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<bool> _isBottomBarVisible = ValueNotifier<bool>(true);

  // Auto reset show BottomBar when change tab
  @override
  void didUpdateWidget(covariant MainMobileLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _isBottomBarVisible.value = true;
    }
  }

  @override
  void dispose() {
    _isBottomBarVisible.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _mainScaffoldKey,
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
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          if (scrollNotification.metrics.axis != .vertical) {
            return false;
          }

          if (scrollNotification is UserScrollNotification) {
            switch (scrollNotification.direction) {
              case .reverse: // Hide bottom bar
                if (_isBottomBarVisible.value) {
                  _isBottomBarVisible.value = false;
                }
                break;
              case .forward: // Show bottom bar
                if (!_isBottomBarVisible.value) {
                  _isBottomBarVisible.value = true;
                }
                break;
              case .idle:
                break;
            }
          }
          return false;
        },
        child: widget.navigationShell,
      ),
      extendBody: true,
      bottomNavigationBar: ValueListenableBuilder<bool>(
        valueListenable: _isBottomBarVisible,
        builder: (context, isVisible, child) {
          return AnimatedSlide(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            offset: isVisible ? Offset.zero : const Offset(0, 1.2),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isVisible ? 1.0 : 0.0,
              child: child,
            ),
          );
        },
        child: BottomNavBar(
          currentIndex: widget.navigationShell.currentIndex + 1,
          onTap: (index) => _onNavItemTap(context, index),
        ),
      ),
    );
  }

  void _onNavItemTap(BuildContext context, int index) {
    if (index == 0) {
      context.read<MainNavigator>().goToCamera();
      return;
    }

    final branchIndex = index - 1;
    context.read<MainNavigator>().goToBranch(
      widget.navigationShell,
      branchIndex,
    );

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
