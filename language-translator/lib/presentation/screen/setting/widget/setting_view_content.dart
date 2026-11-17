import 'package:ai_language_translator/presentation/screen/setting/widget/setting_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingViewContent extends StatelessWidget {
  const SettingViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const .symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                context.l10n.setting_title,
                style: AppTypography.bold.copyWith(
                  fontSize: 28,
                  color: AppColorsPalette.slate900,
                ),
              ),
              const SizedBox(height: 24),
              ResponsiveBuilder(
                xs: (_) => const SettingMobileLayout(),
                md: (_) => const SettingTabletLayout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
