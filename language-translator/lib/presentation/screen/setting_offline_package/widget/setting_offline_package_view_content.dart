import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingOfflinePackageViewContent extends StatelessWidget {
  const SettingOfflinePackageViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: AppColorsPalette.gray50,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.edgeInsets(horizontal: 20, vertical: 24),
          child: ResponsiveBuilder(
            xs: (_) => const SettingOfflinePackageMobileLayout(),
            md: (_) => const SettingOfflinePackageTabletLayout(),
          ),
        ),
      ),
    );
  }
}
