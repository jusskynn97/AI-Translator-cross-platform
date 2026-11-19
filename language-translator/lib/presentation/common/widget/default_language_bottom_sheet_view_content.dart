import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet_mobile_layout.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DefaultLanguageBottomSheetViewContent extends StatelessWidget {
  const DefaultLanguageBottomSheetViewContent({
    super.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
    required this.onCancel,
    required this.onSave,
  });

  final TranslationLanguage sourceLanguage;
  final TranslationLanguage targetLanguage;
  final ValueChanged<TranslationLanguage> onSourceChanged;
  final ValueChanged<TranslationLanguage> onTargetChanged;
  final VoidCallback onSwap;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .vertical(top: .circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: .min,
          children: [
            const _DragHandle(),
            Padding(
              padding: context.edgeInsets(
                left: 20,
                top: 8,
                right: 20,
                bottom: 24,
              ),
              child: ResponsiveBuilder(
                xs: (_) => DefaultLanguageBottomSheetMobileLayout(
                  sourceLanguage: sourceLanguage,
                  targetLanguage: targetLanguage,
                  onSourceChanged: onSourceChanged,
                  onTargetChanged: onTargetChanged,
                  onSwap: onSwap,
                  onCancel: onCancel,
                  onSave: onSave,
                ),
                md: (_) => DefaultLanguageBottomSheetTabletLayout(
                  sourceLanguage: sourceLanguage,
                  targetLanguage: targetLanguage,
                  onSourceChanged: onSourceChanged,
                  onTargetChanged: onTargetChanged,
                  onSwap: onSwap,
                  onCancel: onCancel,
                  onSave: onSave,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(top: 12, bottom: 8),
      child: Container(
        width: 48,
        height: 4,
        decoration: BoxDecoration(
          color: AppColorsPalette.blue700,
          borderRadius: .circular(2),
        ),
      ),
    );
  }
}
