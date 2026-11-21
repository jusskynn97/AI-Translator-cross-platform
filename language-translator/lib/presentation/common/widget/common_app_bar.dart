import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';

/// A common app bar with a back button, and a String for child
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,
    this.title,
    this.onBackPressed,
    this.trailingIcon,
    this.onTrailingPressed,
    this.centerTitle = true,
    this.connectStatus = true,
    this.logo,
    this.logoSpacingFromTitle,
  }) : assert(
         trailingIcon == null || onTrailingPressed != null,
         'onTrailingPressed must not be null when trailingIcon is provided',
       );

  /// Centered title of the app bar
  final String? title;

  /// Optional logo icon
  final Widget? logo;

  /// Distance between logo and title when logo should sit near label.
  final double? logoSpacingFromTitle;

  /// Callback when leading button is pressed
  final VoidCallback? onBackPressed;

  /// Optional trailing icon
  final Widget? trailingIcon;

  /// Callback when trailing icon is pressed
  final VoidCallback? onTrailingPressed;

  final bool centerTitle;

  /// Show online/oflfline status badge
  final bool connectStatus;

  /// Set height of AppBar
  @override
  Size get preferredSize => const .fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: centerTitle ? null : (onBackPressed != null ? 0 : 20),
      automaticallyImplyLeading: onBackPressed != null,
      title: title != null
          ? Row(
              mainAxisSize: .min,
              children: [
                ?logo,
                SizedBox(width: logoSpacingFromTitle),
                Text(
                  title!,
                  style: AppTypography.bold.copyWith(
                    letterSpacing: 0,
                    fontSize: 18,
                  ),
                ),
              ],
            )
          : null,
      backgroundColor: AppColorsPalette.white,
      shape: const Border(
        bottom: BorderSide(color: AppColorsPalette.gray250, width: 1),
      ),
      leadingWidth: 70,
      leading: onBackPressed != null
          ? Padding(
              // These padding metrics are not exactly from design, but these are chosen to ensure:
              // - Left padding is 20
              // - Size is 40x40
              // - App bar's height is 60
              padding: const .fromLTRB(20, 8, 8, 6),
              child: CommonButton.filled(
                padding: const .all(0),
                onPressed: onBackPressed,
                backgroundColor: AppColorsPalette.transparent,
                leadingIcon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
            )
          : null,
      centerTitle: centerTitle,
      actions: [
        if (connectStatus)
          Container(
            padding: const .symmetric(vertical: 4, horizontal: 8),
            decoration: const BoxDecoration(
              color: AppColorsPalette.blue50,
              borderRadius: .all(.circular(9999)),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                Image.asset(AssetConstant.icon.offline, width: 13),
                context.lp(
                  Row(
                    children: [
                      const SizedBox(width: 4),
                      Text(
                        context.l10n.offline,
                        style: AppTypography.regular.copyWith(
                          fontSize: 8,
                          color: AppColorsPalette.gray600,
                        ),
                      ),
                    ],
                  ),

                  smallMobile: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        if (trailingIcon != null)
          Padding(
            padding: const .only(right: 20),
            child: CommonButton.filled(
              height: 40,
              width: 40,
              padding: const .all(0),
              onPressed: onTrailingPressed,
              backgroundColor: AppColorsPalette.transparent,
              trailingIcon: trailingIcon,
            ),
          ),
      ],
    );
  }
}
