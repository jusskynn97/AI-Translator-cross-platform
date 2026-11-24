import 'package:ai_language_translator/presentation/screen/history/widget/history_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryViewContent extends StatelessWidget {
  const HistoryViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: AppColorsPalette.gray50,
        child: SingleChildScrollView(
          padding: context.edgeInsets(left: 20, top: 16, right: 20, bottom: 20),
          child: ResponsiveBuilder(
            xs: (_) => const HistoryMobileLayout(),
            md: (_) => const HistoryTabletLayout(),
          ),
        ),
      ),
    );
  }
}
