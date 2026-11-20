import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainMobileLayout extends StatelessWidget {
  const MainMobileLayout({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final isCameraTab = navigationShell.currentIndex == 0;

    return Scaffold(
      body: navigationShell,
      extendBody: true,
      bottomNavigationBar: isCameraTab
          ? null
          : BottomNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) {
                navigationShell.goBranch(index);
              },
            ),
    );
  }
}
