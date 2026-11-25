import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class NavRailHeader extends StatelessWidget {
  const NavRailHeader({super.key, required this.isExpanded});

  /// A [ValueListenable] that indicates whether the navigation rail is expanded
  final ValueListenable<bool> isExpanded;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Row(
        mainAxisAlignment: .center,
        crossAxisAlignment: .center,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: isExpanded,
            builder: (context, expanded, child) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOutCubic,
                width: expanded ? 32 : 79,
                alignment: .center,
                child: child,
              );
            },
            child: const Logo(size: 32),
          ),

          Flexible(
            child: ValueListenableBuilder<bool>(
              valueListenable: isExpanded,
              builder: (context, expanded, child) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeInCubic,
                  switchOutCurve: Curves.easeOutCubic,
                  child: IgnorePointer(ignoring: !expanded, child: child),
                );
              },
              child: Padding(
                padding: const .only(left: 4),
                child: Text(
                  context.l10n.app_title,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppTypography.bold.copyWith(
                    fontSize: 18,
                    color: AppColorsPalette.slate900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Logo extends StatelessWidget {
  const Logo({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Image.asset(AssetConstant.image.logo, width: size, height: size);
  }
}
