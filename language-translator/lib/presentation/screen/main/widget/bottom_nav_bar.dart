import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar_custom_painter.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar_home_item.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/bottom_nav_bar_item_widget.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/nav_bar_items_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

const int _kHomeBranchIndex = 2;

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: .only(
        left: context.lp(context.w(30), tablet: context.h(60)),
        right: context.lp(context.w(30), tablet: context.h(60)),
        bottom: context.h(20),
      ),
      child: _NavBarLayout(
        currentIndex: currentIndex,
        items: NavBarItemConstant.navBarItems,
        onTap: onTap,
      ),
    );
  }
}

class _NavBarLayout extends StatefulWidget {
  const _NavBarLayout({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<NavBarItem> items;
  final ValueChanged<int> onTap;

  @override
  State<_NavBarLayout> createState() => _NavBarLayoutState();
}

class _NavBarLayoutState extends State<_NavBarLayout> {
  @override
  Widget build(BuildContext context) {
    final double navBarHeight = context.lp(70, tablet: 90, smallMobile: 65);
    final double activeSizeNormal = context.lp(48, tablet: 64, smallMobile: 44);
    final double fabRadius = context.lp(32, tablet: 42, smallMobile: 30);
    // The gap between the Home button and the recessed area
    final fabGap = context.w(6);
    // The depth to which the Home button sinks into the nav bar — the remainder (fabRadius - fabSink)
    // will rise above the nav bar's edge, creating a "floating" effect
    final fabSink = fabRadius * 0.45;
    final double notchShoulderRadius = context.lp(
      32,
      tablet: 38,
      smallMobile: 28,
    );
    final double cornerRadius = context.lp(32, tablet: 38, smallMobile: 28);
    // Minimum safe distance to prevent the indicator/fab from touching the left or right edge
    final edgeInset = context.w(4);

    return SizedBox(
      height: navBarHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / widget.items.length;
          final isHome = widget.currentIndex == _kHomeBranchIndex;

          /// The center of the Home button is always in the middle of the nav bar
          final homeCenterX = ((_kHomeBranchIndex + 0.5) * tabWidth).clamp(
            fabRadius + edgeInset,
            constraints.maxWidth - fabRadius - edgeInset,
          );

          final activeCenterX = (widget.currentIndex + 0.5) * tabWidth;
          final rawLeft = activeCenterX - (activeSizeNormal / 2);
          final left = rawLeft.clamp(
            edgeInset,
            constraints.maxWidth - activeSizeNormal - edgeInset,
          );
          final top = (navBarHeight - activeSizeNormal) / 2;

          return Stack(
            clipBehavior: .none,
            children: [
              _Background(
                height: navBarHeight,
                notchCenterX: homeCenterX,
                notchRadius: fabRadius + fabGap,
                notchSink: fabSink,
                notchShoulderRadius: notchShoulderRadius,
                cornerRadius: cornerRadius,
              ),
              if (!isHome)
                _ActiveIndicator(left: left, top: top, size: activeSizeNormal),
              BottomNavBarItemWidget(
                items: widget.items,
                currentIndex: widget.currentIndex,
                onTap: widget.onTap,
              ),
              BottomNavBarHomeItem(
                centerX: homeCenterX,
                radius: fabRadius,
                sink: fabSink,
                isActive: isHome,
                item: widget.items.firstWhere(
                  (e) => e.branchIndex == _kHomeBranchIndex,
                ),
                onTap: () => widget.onTap(_kHomeBranchIndex),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The background of the bottom navigation bar, including the notch for the Home button
class _Background extends StatelessWidget {
  const _Background({
    required this.height,
    required this.notchCenterX,
    required this.notchRadius,
    required this.notchSink,
    required this.notchShoulderRadius,
    required this.cornerRadius,
  });

  /// The height of the bottom navigation bar
  final double height;

  /// The center of the notch for the Home button
  final double notchCenterX;

  /// The radius of the notch for the Home button
  final double notchRadius;

  /// The depth to which the Home button sinks into the nav bar — the remainder (notchRadius - notchSink)
  final double notchSink;

  /// The radius of the shoulder curves on either side of the notch
  final double notchShoulderRadius;

  /// The radius of the corners of the bottom navigation bar
  final double cornerRadius;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: BottomNavBarCustomPainter(
            color: AppColorsPalette.white,
            notchCenterX: notchCenterX,
            notchRadius: notchRadius,
            notchSink: notchSink,
            notchShoulderRadius: notchShoulderRadius,
            cornerRadius: cornerRadius,
          ),
          child: SizedBox(height: height),
        ),
      ),
    );
  }
}

class _ActiveIndicator extends StatelessWidget {
  const _ActiveIndicator({
    required this.left,
    required this.top,
    required this.size,
  });

  final double left;
  final double top;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      left: left,
      top: top,
      width: size,
      height: size,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: AppColorsPalette.blue800,
          shape: .circle,
        ),
      ),
    );
  }
}
