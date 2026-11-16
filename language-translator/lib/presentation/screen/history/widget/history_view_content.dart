import 'package:ai_language_translator/presentation/screen/history/widget/history_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryViewContent extends StatelessWidget {
  const HistoryViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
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
