import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail_footer.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail_header.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/nav_rail_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class NavRail extends StatefulWidget {
  const NavRail({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<NavRail> createState() => _NavRailState();
}

class _NavRailState extends State<NavRail> {
  final ValueNotifier<bool> _isExpanded = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isExpanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use a ValueListenableBuilder to rebuild the widget when the expansion state changes
    return ValueListenableBuilder<bool>(
      valueListenable: _isExpanded,
      builder: (context, expanded, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: expanded ? 280 : 80,
          decoration: const BoxDecoration(
            color: AppColorsPalette.white,
            border: Border(
              right: BorderSide(color: AppColorsPalette.gray200, width: 1),
            ),
          ),
          child: child,
        );
      },
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Header section of the navigation rail
            NavRailHeader(isExpanded: _isExpanded),

            // Navigation items in the rail
            NavRailItems(
              currentIndex: widget.currentIndex,
              isExpanded: _isExpanded,
              onTap: widget.onTap,
            ),
            // Footer section of the navigation rail
            NavRailFooter(
              isExpanded: _isExpanded,
              onToggleExpanded: _toggleExpanded,
            ),
          ],
        ),
      ),
    );
  }

  void _toggleExpanded() {
    _isExpanded.value = !_isExpanded.value;
  }
}
