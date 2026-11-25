import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/enumeration/corner_position.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CameraScanOverlay extends StatelessWidget {
  const CameraScanOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          // Top gradient for top bar readability
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .topCenter,
                  end: .bottomCenter,
                  colors: [
                    AppColorsPalette.black.withValues(alpha: 0.7),
                    AppColorsPalette.black.withValues(alpha: 0.3),
                    AppColorsPalette.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Bottom gradient for bottom controls readability
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 220,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .bottomCenter,
                  end: .topCenter,
                  colors: [
                    AppColorsPalette.black.withValues(alpha: 0.8),
                    AppColorsPalette.black.withValues(alpha: 0.4),
                    AppColorsPalette.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Center scan framing guides
          Center(
            child: Column(
              mainAxisSize: .min,
              children: [
                Container(
                  width: context.w(320).clamp(260.0, 420.0),
                  height: context.h(280).clamp(220.0, 360.0),
                  decoration: BoxDecoration(
                    borderRadius: .circular(24),
                    border: .all(
                      color: AppColorsPalette.white.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: const Stack(
                    children: [
                      // Top Left corner
                      Positioned(
                        top: -1,
                        left: -1,
                        child: _CornerMarker(corner: .topLeft),
                      ),
                      // Top Right corner
                      Positioned(
                        top: -1,
                        right: -1,
                        child: _CornerMarker(corner: .topRight),
                      ),
                      // Bottom Left corner
                      Positioned(
                        bottom: -1,
                        left: -1,
                        child: _CornerMarker(corner: .bottomLeft),
                      ),
                      // Bottom Right corner
                      Positioned(
                        bottom: -1,
                        right: -1,
                        child: _CornerMarker(corner: .bottomRight),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const .symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColorsPalette.black.withValues(alpha: 0.5),
                    borderRadius: .circular(20),
                  ),
                  child: Text(
                    context.l10n.camera_scan_hint,
                    style: AppTypography.medium.copyWith(
                      fontSize: 13,
                      color: AppColorsPalette.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// L-shaped corner marker for the camera scan framing box.
class _CornerMarker extends StatelessWidget {
  const _CornerMarker({required this.corner});

  /// The position of this corner marker.
  final CornerPosition corner;

  /// Builds the corner marker container with border accents.
  @override
  Widget build(BuildContext context) {
    const double size = 28;
    const double thickness = 3.5;
    const Color color = AppColorsPalette.white;
    const Radius radius = .circular(24);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border(
          top: corner == .topLeft || corner == .topRight
              ? const BorderSide(color: color, width: thickness)
              : .none,
          bottom: corner == .bottomLeft || corner == .bottomRight
              ? const BorderSide(color: color, width: thickness)
              : .none,
          left: corner == .topLeft || corner == .bottomLeft
              ? const BorderSide(color: color, width: thickness)
              : .none,
          right: corner == .topRight || corner == .bottomRight
              ? const BorderSide(color: color, width: thickness)
              : .none,
        ),
        borderRadius: .only(
          topLeft: corner == .topLeft ? radius : .zero,
          topRight: corner == .topRight ? radius : .zero,
          bottomLeft: corner == .bottomLeft ? radius : .zero,
          bottomRight: corner == .bottomRight ? radius : .zero,
        ),
      ),
    );
  }
}
