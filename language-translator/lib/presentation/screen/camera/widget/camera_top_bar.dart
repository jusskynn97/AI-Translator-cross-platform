import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/camera/camera_navigator.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CameraTopBar extends StatelessWidget {
  const CameraTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const .symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                CommonButton.outline(
                  onPressed: () {
                    context.read<CameraViewModel>().disposeCamera();
                    context.read<CameraNavigator>().goBack();
                  },
                  width: 40,
                  height: 40,
                  padding: .zero,
                  borderWidth: 0,
                  borderColor: AppColorsPalette.transparent,
                  leadingIcon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColorsPalette.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  context.l10n.app_title,
                  style: AppTypography.medium.copyWith(
                    fontSize: 18,
                    color: AppColorsPalette.white,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 12),
                CommonButton.outline(
                  onPressed: () {
                    context.read<CameraViewModel>().disposeCamera();
                    context.read<CameraNavigator>().goToSetting();
                  },
                  width: 40,
                  height: 40,
                  padding: .zero,
                  borderWidth: 0,
                  borderColor: AppColorsPalette.transparent,
                  leadingIcon: Image.asset(
                    AssetConstant.icon.settingWhite,
                    width: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Center(child: ChangeLanguageBar()),
          ],
        ),
      ),
    );
  }
}
