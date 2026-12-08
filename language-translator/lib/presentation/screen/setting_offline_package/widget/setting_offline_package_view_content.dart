import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_state.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingOfflinePackageViewContent extends StatelessWidget {
  const SettingOfflinePackageViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      SettingOfflinePackageViewModel,
      SettingOfflinePackageState
    >(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        final error = state.errorMessage;
        if (error == null) return;
        final message = error == 'NO_INTERNET'
            ? context.l10n.no_internet_connection
            : context.l10n.something_went_wrong;
        ToastUtility.show(context, message, isErrorMessage: true);
        context.read<SettingOfflinePackageViewModel>().clearErrorMessage();
      },
      child: SafeArea(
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
      ),
    );
  }
}
