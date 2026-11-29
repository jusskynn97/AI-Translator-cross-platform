import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';

class CommonSwitch extends StatelessWidget {
  const CommonSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 50.0,
    this.height = 28.0,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final thumbSize = height - 4.0;
    const duration = Duration(milliseconds: 250);
    const curve = Curves.easeInOutCubic;

    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      behavior: .opaque,
      child: ClipRRect(
        borderRadius: .circular(height / 2),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              // Inactive background (gray)
              Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: .circular(height / 2),
                  color: AppColorsPalette.gray250,
                ),
              ),

              // Active background (gradient) with smooth cross-fade opacity
              AnimatedOpacity(
                opacity: value ? 1.0 : 0.0,
                duration: duration,
                curve: curve,
                child: Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: .circular(height / 2),
                    gradient: const LinearGradient(
                      colors: [
                        AppColorsPalette.blue800,
                        AppColorsPalette.indigo700,
                        AppColorsPalette.blue500,
                        AppColorsPalette.blue600,
                      ],
                      begin: .topLeft,
                      end: .bottomRight,
                    ),
                  ),
                ),
              ),

              // Sliding thumb
              Padding(
                padding: const .all(2.0),
                child: AnimatedAlign(
                  duration: duration,
                  curve: curve,
                  alignment: value ? .centerRight : .centerLeft,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      color: AppColorsPalette.white,
                      shape: .circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColorsPalette.black.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 1.5),
                        ),
                        BoxShadow(
                          color: AppColorsPalette.black.withValues(alpha: 0.06),
                          blurRadius: 2,
                          offset: const Offset(0, 0.5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: value ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: value ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 150),
                          child: Icon(
                            Icons.check_rounded,
                            size: thumbSize * 0.65,
                            color: AppColorsPalette.blue700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
