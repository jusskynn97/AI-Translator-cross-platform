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

    return GestureDetector(
      onTap: () => onChanged?.call(!value),
      behavior: .opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: width,
        height: height,
        padding: const .all(2),
        decoration: BoxDecoration(
          borderRadius: .circular(height / 2),
          gradient: value
              ? const LinearGradient(
                  colors: [
                    AppColorsPalette.blue800,
                    AppColorsPalette.indigo700,
                    AppColorsPalette.blue500,
                    AppColorsPalette.blue600,
                  ],
                  begin: .topLeft,
                  end: .bottomRight,
                )
              : null,
          color: value ? null : AppColorsPalette.gray250,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value ? .centerRight : .centerLeft,
          child: Container(
            width: thumbSize,
            height: thumbSize,
            decoration: const BoxDecoration(
              color: AppColorsPalette.white,
              shape: .circle,
            ),
            child: value
                ? const Center(
                    child: Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: AppColorsPalette.blue700,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
