import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/offline_speech_models.dart';
import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/setting_offline_package_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_state.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/offline_storage_card.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/package_list_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingOfflinePackageMobileLayout extends StatelessWidget {
  const SettingOfflinePackageMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        spacing: 32,
        children: [
          const OfflineSpeechModels(),

          // Storage Usage Card
          BlocSelector<
            SettingOfflinePackageViewModel,
            SettingOfflinePackageState,
            ({double used, double total})
          >(
            selector: (state) =>
                (used: state.storageUsed, total: state.storageTotal),
            builder: (context, storage) {
              return OfflineStorageCard(storageUsed: storage.used);
            },
          ),

          // Ready Packages Section
          BlocSelector<
            SettingOfflinePackageViewModel,
            SettingOfflinePackageState,
            ({List<OfflinePackage> packages, bool isLoading})
          >(
            selector: (state) => (
              packages: state.readyPackages,
              isLoading: state.status == .loading,
            ),
            builder: (context, data) {
              return _PackageSection(
                title: context.l10n.setting_offline_ready,
                packages: data.packages,
                isLoading: data.isLoading,
              );
            },
          ),

          // Available Packages Section
          BlocSelector<
            SettingOfflinePackageViewModel,
            SettingOfflinePackageState,
            ({List<OfflinePackage> packages, bool isLoading})
          >(
            selector: (state) => (
              packages: state.availablePackages,
              isLoading: state.status == .loading,
            ),
            builder: (context, data) {
              return _PackageSection(
                title: context.l10n.setting_offline_available,
                packages: data.packages,
                isLoading: data.isLoading,
              );
            },
          ),
          Padding(
            padding: const .symmetric(horizontal: 16),
            child: Text(
              context.l10n.setting_offline_note,
              style: AppTypography.regular.copyWith(
                fontSize: 14,
                height: 24 / 14,
                color: AppColorsPalette.gray600,
              ),
              textAlign: .center,
            ),
          ),
          const _BackButton(),
        ],
      ),
    );
  }
}

class _PackageSection extends StatelessWidget {
  const _PackageSection({
    required this.title,
    required this.packages,
    this.isLoading = false,
  });

  final String title;
  final List<OfflinePackage> packages;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .only(left: 4),
          child: Text(
            title,
            style: AppTypography.bold.copyWith(
              fontSize: context.lp(20, smallMobile: 18),
              height: 28 / 20,
              color: AppColorsPalette.slate900,
            ),
          ),
        ),
        SizedBox(height: context.h(16)),
        if (isLoading && packages.isEmpty)
          const Center(
            child: Padding(
              padding: .symmetric(vertical: 24),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColorsPalette.indigo700,
                  ),
                ),
              ),
            ),
          )
        else if (packages.isEmpty)
          Center(
            child: Text(
              context.l10n.setting_offline_no_items,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(16, smallMobile: 14),
                fontStyle: .italic,
                height: 28 / 20,
                color: AppColorsPalette.gray600,
              ),
            ),
          ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: packages.length,
          separatorBuilder: (_, _) => SizedBox(height: context.h(12)),
          itemBuilder: (context, index) {
            final package = packages[index];
            return PackageListItem(key: ValueKey(package.id), package: package);
          },
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: CommonButton.outline(
        text: context.l10n.back,
        onPressed: () =>
            context.read<SettingOfflinePackageNavigator>().goBack(),
        cornerRadius: 16,
        width: .infinity,
        borderColor: AppColorsPalette.gray250,
        textStyle: AppTypography.semiBold.copyWith(
          fontSize: 16,
          height: 20 / 16,
          color: AppColorsPalette.gray600,
        ),
      ),
    );
  }
}
