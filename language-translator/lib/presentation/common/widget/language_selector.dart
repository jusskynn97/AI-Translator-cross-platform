import 'dart:io';

import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';

class LanguageSelector extends StatefulWidget {
  const LanguageSelector({
    super.key,
    required this.fontSize,
    required this.selectorType,
    required this.barWidth,
  });

  final double fontSize;
  final LanguageType selectorType;

  final double barWidth;

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  final LayerLink _layerLink = LayerLink();

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: Platform.isAndroid ? showOverlay : showBottomSheet,
        child: _LanguageButton(fontSize: widget.fontSize, alignment: .center),
      ),
    );
  }

  void showOverlay() {
    // TODO: Show overlay for language selection
  }

  void showBottomSheet() {
    // TODO: Show bottom sheet for language selection
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.fontSize, required this.alignment});
  final double fontSize;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Row(
        mainAxisSize: .min,
        spacing: 8,
        children: [
          Flexible(
            child: Text(
              // TODO: Replace with selected language
              'Auto-detect',
              maxLines: 1,
              overflow: .ellipsis,
              style: AppTypography.regular.copyWith(
                fontSize: fontSize,
                height: 20 / fontSize,
                color: AppColorsPalette.slate900,
              ),
            ),
          ),
          Image.asset(
            AssetConstant.icon.downArrow,
            width: context.lp(8, tablet: 12),
            fit: .contain,
          ),
        ],
      ),
    );
  }
}
