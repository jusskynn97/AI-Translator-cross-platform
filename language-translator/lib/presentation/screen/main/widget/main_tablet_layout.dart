import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainTabletLayout extends StatelessWidget {
  const MainTabletLayout({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    final isCameraTab = navigationShell.currentIndex == 0;

    if (isCameraTab) {
      return Scaffold(body: navigationShell, extendBody: true);
    }

    if (!isLandscape) {
      return Scaffold(
        body: navigationShell,
        extendBody: true,
        bottomNavigationBar: BottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) {
            navigationShell.goBranch(index);
          },
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavRail(
            currentIndex: navigationShell.currentIndex,
            onTap: (index) {
              navigationShell.goBranch(index);
            },
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
