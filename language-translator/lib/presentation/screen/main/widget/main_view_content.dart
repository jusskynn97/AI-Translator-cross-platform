import 'package:ai_language_translator/presentation/screen/main/widget/main_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/main_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';

class MainViewContent extends StatelessWidget {
  const MainViewContent({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      xs: (_) => MainMobileLayout(navigationShell: navigationShell),
      md: (_) => MainTabletLayout(navigationShell: navigationShell),
    );
  }
}
