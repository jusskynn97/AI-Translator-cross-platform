import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/setting_offline_package_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_tablet_layout.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingOfflinePackageViewContent extends StatelessWidget {
  const SettingOfflinePackageViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        onBackPressed: () =>
            context.read<SettingOfflinePackageNavigator>().goBack(),
      ),
      body: SafeArea(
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
