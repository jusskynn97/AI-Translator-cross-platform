import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_tablet_layout.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeViewContent extends StatelessWidget {
  const HomeViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        onBackPressed: null,
        title: 'AI Language Translator',
        centerTitle: false,
      ),
      body: GestureDetector(
        behavior: .translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: context.edgeInsets(
              left: 20,
              top: 24,
              right: 20,
              bottom: 0,
            ),
            child: ResponsiveBuilder(
              xs: (_) => const HomeMobileLayout(),
              md: (_) => const HomeTabletLayout(),
            ),
          ),
        ),
      ),
    );
  }
}
