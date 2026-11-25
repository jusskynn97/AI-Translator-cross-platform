import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class BottomNavBarHomeItem extends StatelessWidget {
  const BottomNavBarHomeItem({
    super.key,
    required this.centerX,
    required this.radius,
    required this.sink,
    required this.isActive,
    required this.item,
    required this.onTap,
  });

  /// The center of the notch for the Home button
  final double centerX;

  /// The radius of the notch for the Home button
  final double radius;

  /// The depth to which the Home button sinks into the nav bar — the remainder (notchRadius - notchSink)
  final double sink;

  /// Whether the Home button is currently active
  final bool isActive;

  /// The navigation item represented by this button
  final NavBarItem item;

  /// Callback function to be invoked when the button is tapped
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double diameter = radius * 2;
    final double iconSize = context.lp(26, tablet: 30, smallMobile: 23);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      left: centerX - radius,
      top: -(radius - sink),
      width: diameter,
      height: diameter,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isActive ? AppColorsPalette.blue800 : AppColorsPalette.white,
            shape: .circle,
            boxShadow: [
              BoxShadow(
                color: AppColorsPalette.black.withValues(alpha: 0.1),
                blurRadius: 6,
                spreadRadius: -1,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: AppColorsPalette.black.withValues(alpha: 0.1),
                blurRadius: 4,
                spreadRadius: -2,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: AnimatedCrossFade(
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
            ),
          ),
        ),
      ),
    );
  }
}
