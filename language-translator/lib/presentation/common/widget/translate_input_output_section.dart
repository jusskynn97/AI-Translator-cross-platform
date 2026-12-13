import 'package:ai_language_translator/presentation/common/widget/text_input_panel.dart';
import 'package:flutter/material.dart';

class TranslateInputOutputSection extends StatelessWidget {
  const TranslateInputOutputSection({
    super.key,
    required this.sourceText,
    required this.targetText,
    required this.isEditing,
    required this.onTap,
    required this.onChanged,
    required this.onClear,
    this.isLoading = false,
    this.onReport,
    this.isLandscape = false,
  });

  final String sourceText;
  final String targetText;
  final bool isLandscape;
  final bool isEditing;
  final bool isLoading;
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final sourcePanel = TextInputPanel(
      languageType: .source,
      text: sourceText,
      enabled: isEditing,
      onTap: onTap,
      onChanged: onChanged,
      onClear: onClear,
    );

    final targetPanel = TextInputPanel(
      languageType: .target,
      text: targetText,
      isLoading: isLoading,
      onReport: onReport,
    );

    if (!isLandscape) {
      return Column(spacing: 16, children: [sourcePanel, targetPanel]);
    } else {
      return Row(
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          Expanded(child: sourcePanel),
          Expanded(child: targetPanel),
        ],
      );
    }
  }
}
