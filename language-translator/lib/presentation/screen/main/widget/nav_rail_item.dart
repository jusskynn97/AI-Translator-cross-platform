import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail_item_tile.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/nav_bar_items_constant.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class NavRailItems extends StatelessWidget {
  const NavRailItems({
    super.key,
    required this.currentIndex,
    required this.isExpanded,
    required this.onTap,
  });

  final int currentIndex;
  final ValueListenable<bool> isExpanded;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final activeIndex = NavBarItemConstant.navBarItems.indexWhere(
      (item) => item.branchIndex == currentIndex,
    );

    return Expanded(
      child: Center(
        child: SizedBox(
          height: NavBarItemConstant.navBarItems.length * 72,
          child: Stack(
            children: [
              // Indicator
              ValueListenableBuilder<bool>(
                valueListenable: isExpanded,
                builder: (context, expanded, child) {
                  return AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    left: 16,
                    top: activeIndex >= 0 ? activeIndex * 72 + 12 : 0,
                    width: expanded ? 248 : 48,
                    height: 48,
                    child: child!,
                  );
                },
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColorsPalette.blue800,
                    borderRadius: .all(.circular(24)),
                  ),
                ),
              ),

              Column(
                mainAxisSize: .min,
                children: [
                  for (final item in NavBarItemConstant.navBarItems)
                    NavRailItemTile(
                      key: ValueKey(item.branchIndex),
                      title: item.labelBuilder(context),
                      item: item,
                      isActive: currentIndex == item.branchIndex,
                      isExpanded: isExpanded,
                      onTap: () => onTap(item.branchIndex),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
