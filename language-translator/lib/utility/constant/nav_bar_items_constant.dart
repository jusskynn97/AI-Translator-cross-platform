import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class NavBarItemConstant {
  const NavBarItemConstant._();

  static final List<NavBarItem> navBarItems = [
    NavBarItem(
      branchIndex: 0,
      inactiveIcon: AssetConstant.icon.cameraNavbarGray,
      activeIcon: AssetConstant.icon.cameraNavbarWhite,
      labelBuilder: (context) => context.l10n.nav_camera,
    ),
    NavBarItem(
      branchIndex: 1,
      inactiveIcon: AssetConstant.icon.micNavbarGray,
      activeIcon: AssetConstant.icon.micNavbarWhite,
      labelBuilder: (context) => context.l10n.nav_voice,
    ),
    NavBarItem(
      branchIndex: 2,
      inactiveIcon: AssetConstant.icon.homeNavbarBlue,
      inactiveIconNavRail: AssetConstant.icon.homeNavbarGray,
      activeIcon: AssetConstant.icon.homeNavbarWhite,
      labelBuilder: (context) => context.l10n.nav_home,
    ),
    NavBarItem(
      branchIndex: 3,
      inactiveIcon: AssetConstant.icon.documentNavbarGray,
      activeIcon: AssetConstant.icon.documentNavbarWhite,
      labelBuilder: (context) => context.l10n.nav_document,
    ),
    NavBarItem(
      branchIndex: 4,
      inactiveIcon: AssetConstant.icon.conversationNavbarGray,
      activeIcon: AssetConstant.icon.conversationNavbarWhite,
      labelBuilder: (context) => context.l10n.nav_conversation,
    ),
  ];
}
