import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

const int _kHomeBranchIndex = 2;

class BottomNavBarItemWidget extends StatelessWidget {
  const BottomNavBarItemWidget({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final double iconSize = context.lp(24, tablet: 28, smallMobile: 21);

    return Positioned.fill(
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                behavior: .translucent,
                onTap: () => onTap(item.branchIndex),
                child: item.branchIndex == _kHomeBranchIndex
                    ? const SizedBox.shrink()
                    : Center(
                        child: _NavBarItemSwitcher(
                          item: item,
                          isActive: currentIndex == item.branchIndex,
                          iconSize: iconSize,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavBarItemSwitcher extends StatelessWidget {
  const _NavBarItemSwitcher({
    required this.item,
    required this.isActive,
    required this.iconSize,
  });

  final NavBarItem item;
  final bool isActive;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      firstChild: Image.asset(
        item.inactiveIcon,
        width: iconSize,
        height: iconSize,
      ),
      secondChild: Image.asset(
        item.activeIcon,
        width: iconSize,
        height: iconSize,
      ),
      crossFadeState: isActive ? .showSecond : .showFirst,
      duration: const Duration(milliseconds: 200),
    );
  }
}
