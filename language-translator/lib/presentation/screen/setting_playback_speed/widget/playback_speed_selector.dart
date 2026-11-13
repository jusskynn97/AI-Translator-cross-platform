import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class PlaybackSpeedSelector extends StatelessWidget {
  const PlaybackSpeedSelector({
    super.key,
    required this.selectedSpeed,
    required this.onSpeedSelected,
  });

  final double selectedSpeed;
  final ValueChanged<double> onSpeedSelected;

  static const List<double> _speeds = [0.75, 1.0, 1.25, 1.5];

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(24),
        border: .all(width: 1, color: AppColorsPalette.gray250),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 8,
            color: AppColorsPalette.black.withValues(alpha: 0.04),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: .circular(24),
        child: Column(
          mainAxisSize: .min,
          children: List.generate(_speeds.length, (index) {
            final speed = _speeds[index];
            final isSelected = speed == selectedSpeed;
            final showDivider = index < _speeds.length - 1;
            return Material(
              color: AppColorsPalette.transparent,
              child: InkWell(
                onTap: () => onSpeedSelected(speed),
                child: Container(
                  padding: context.edgeInsets(horizontal: 24, vertical: 22),
                  decoration: BoxDecoration(
                    border: showDivider
                        ? const Border(
                            bottom: BorderSide(
                              color: AppColorsPalette.gray250,
                              width: 1,
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${speed.toStringAsFixed(speed.truncateToDouble() == speed ? 1 : 2)}x',
                          style: AppTypography.semiBold.copyWith(
                            fontSize: context.lp(20, tablet: 24, smallMobile: 18),
                            height: 28 / 20,
                            color: isSelected
                                ? AppColorsPalette.blue700
                                : AppColorsPalette.slate900,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Image.asset(
                          AssetConstant.icon.tickBlue,
                          width: context.w(24),
                          height: context.h(24),
                          fit: .contain,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
