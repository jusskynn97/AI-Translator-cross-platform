import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PremiumUpgradeTitleSection extends StatelessWidget {
  const PremiumUpgradeTitleSection({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: .infinity,
      child: Column(
        mainAxisSize: .max,
        crossAxisAlignment: .center,
        children: [
          Padding(
            padding: context.edgeInsets(bottom: context.lp(16, tablet: 14)),
            // Icon star
            child: SizedBox(
              width: context.lp(context.w(96), tablet: context.w(74)),
              height: context.lp(context.h(96), tablet: context.h(74)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColorsPalette.lavender50,
                  shape: .circle,
                  border: .all(
                    color: AppColorsPalette.gray250.withValues(alpha: 0.5),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorsPalette.black.withValues(alpha: 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Image.asset(
                    AssetConstant.icon.starBlue,
                    width: context.lp(
                      context.w(40),
                      tablet: isLandscape ? context.w(12) : context.w(20),
                    ),
                    fit: .contain,
                  ),
                ),
              ),
            ),
          ),
          // Title
          Padding(
            padding: context.edgeInsets(bottom: context.lp(8, tablet: 6)),
            child: Text(
              context.l10n.premium_upgrade_title,
              style: AppTypography.bold.copyWith(
                fontSize: context.lp(
                  context.sp(28),
                  tablet: isLandscape ? context.sp(12) : context.sp(16),
                ),
                height: 34 / 28,
              ),
            ),
          ),
          // Description
          Padding(
            padding: const .only(bottom: 24.0),
            child: Text(
              context.l10n.premium_upgrade_description,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(
                  context.sp(16),
                  tablet: isLandscape ? context.sp(8) : context.sp(10),
                ),
                height: 1.5,
                color: AppColorsPalette.gray850,
              ),
              textAlign: .center,
            ),
          ),
        ],
      ),
    );
  }
}
