import 'package:ai_language_translator/presentation/screen/home/widget/home_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_tablet_layout.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeViewContent extends StatelessWidget {
  const HomeViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: .translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          bottom: false,
          child: ResponsiveBuilder(
            xs: (_) => const HomeMobileLayout(),
            md: (_) => const HomeTabletLayout(),
          ),
        ),
      ),
    );
  }
}
