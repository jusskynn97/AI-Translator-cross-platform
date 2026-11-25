import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PackageListItem extends StatelessWidget {
  const PackageListItem({super.key, required this.package});

  final OfflinePackage package;

  @override
  Widget build(BuildContext context) {
    final isTranslation = package.type == .translation;

    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(width: 1, color: AppColorsPalette.gray250),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColorsPalette.lavender50,
              shape: .circle,
            ),
            child: Center(
              child: isTranslation
                  ? Image.asset(
                      AssetConstant.icon.translate,
                      width: 22,
                      height: 20,
                      fit: .contain,
                    )
                  : Image.asset(
                      AssetConstant.icon.micBlue,
                      width: 14,
                      height: 19,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                if (package.isBiLanguage)
                  // Display language pair for bi-language packages
                  Text.rich(
                    TextSpan(
                      style: AppTypography.semiBold.copyWith(
                        fontSize: context.lp(16, tablet: 17),
                        height: 22 / 16,
                        color: AppColorsPalette.slate900,
                      ),
                      children: [
                        TextSpan(text: package.fromLanguage?.displayName),
                        WidgetSpan(
                          alignment: .middle,
                          child: Padding(
                            padding: const .symmetric(horizontal: 6),
                            child: Image.asset(
                              AssetConstant.icon.swapBlue,
                              width: 13,
                              height: 12,
                            ),
                          ),
                        ),
                        TextSpan(text: package.toLanguage?.displayName),
                      ],
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  )
                else
                  // Display single language for single-language packages
                  Text(
                    package.name,
                    style: AppTypography.semiBold.copyWith(
                      fontSize: context.lp(16, tablet: 17),
                      height: 22 / 16,
                      color: AppColorsPalette.slate900,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                SizedBox(height: context.h(4)),
                Text(
                  isTranslation
                      ? '${context.l10n.setting_offline_text_translation_pack} • ${package.size}'
                      : '${context.l10n.setting_offline_for_voice_recognition} • ${package.size}',
                  style: AppTypography.regular.copyWith(
                    fontSize: context.lp(14, tablet: 15),
                    height: 20 / 14,
                    color: AppColorsPalette.gray500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: context.w(12)),

          // Download or Delete button
          package.isReady
              ? CommonButton.outline(
                  key: ValueKey(package.id),
                  width: 30,
                  height: 30,
                  padding: .zero,
                  borderColor: AppColorsPalette.transparent,
                  borderWidth: 0,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.deleteRed,
                    width: 16,
                    height: 18,
                  ),
                  onPressed: () {
                    context
                        .read<SettingOfflinePackageViewModel>()
                        .deletePackage(package);
                  },
                )
              : CommonButton.outline(
                  key: ValueKey(package.id),
                  width: 30,
                  height: 30,
                  padding: .zero,
                  borderColor: AppColorsPalette.transparent,
                  borderWidth: 0,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.download,
                    width: 16,
                  ),
                  onPressed: () {
                    context
                        .read<SettingOfflinePackageViewModel>()
                        .downloadPackage(package);
                  },
                ),
        ],
      ),
    );
  }
}
