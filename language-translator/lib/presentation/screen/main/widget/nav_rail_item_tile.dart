import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class NavRailItemTile extends StatelessWidget {
  const NavRailItemTile({
    super.key,
    required this.item,
    required this.title,
    required this.isActive,
    required this.isExpanded,
    required this.onTap,
  });

  final NavBarItem item;
  final String title;
  final bool isActive;
  final ValueListenable<bool> isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: .translucent,
      onTap: onTap,
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            SizedBox(
              width: 79,
              child: Center(
                child: AnimatedCrossFade(
                  firstChild: Image.asset(
                    item.inactiveIconNavRail,
                    width: 24,
                    height: 24,
                  ),
                  secondChild: Image.asset(
                    item.activeIcon,
                    width: 24,
                    height: 24,
                  ),
                  crossFadeState: isActive ? .showSecond : .showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: isExpanded,
                builder: (context, expanded, child) {
                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: expanded ? 1 : 0,
                    child: child,
                  );
                },
                child: Text(
                  title,
                  style: AppTypography.bold.copyWith(
                    fontSize: 16,
                    color: isActive
                        ? AppColorsPalette.white
                        : AppColorsPalette.gray600,
                  ),
                  maxLines: 1,
                  overflow: .clip,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
