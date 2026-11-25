import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavRailFooter extends StatelessWidget {
  const NavRailFooter({
    super.key,
    required this.isExpanded,
    required this.onToggleExpanded,
  });

  final ValueListenable<bool> isExpanded;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Stack(
        children: [
          // Offline Icon
          ValueListenableBuilder<bool>(
            valueListenable: isExpanded,
            builder: (context, expanded, child) {
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: 20,
                bottom: expanded ? 56 : 96,
                child: child!,
              );
            },
            child: _buildIconButton(
              color: AppColorsPalette.lavender100,
              iconAsset: AssetConstant.icon.offline,
            ),
          ),

          // Setting Icon
          ValueListenableBuilder<bool>(
            valueListenable: isExpanded,
            builder: (context, expanded, child) {
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: 20,
                bottom: expanded ? 12 : 52,
                child: child!,
              );
            },
            child: _buildIconButton(
              iconAsset: AssetConstant.icon.settingGray,
              onTap: () => context.pushNamed(RouterEndpoint.setting.name),
            ),
          ),

          // Collapse Icon
          ValueListenableBuilder<bool>(
            valueListenable: isExpanded,
            builder: (context, expanded, child) {
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: expanded ? 220 : 20,
                bottom: 12,
                child: AnimatedRotation(
                  duration: const Duration(milliseconds: 300),
                  turns: expanded ? 0.5 : 0,
                  child: child,
                ),
              );
            },
            child: _buildIconButton(
              iconAsset: AssetConstant.icon.collapse,
              onTap: onToggleExpanded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required String iconAsset,
    VoidCallback? onTap,
    Color color = AppColorsPalette.transparent,
  }) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Image.asset(iconAsset, width: 21, height: 21, fit: .contain),
          ),
        ),
      ),
    );
  }
}
