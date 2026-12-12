import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet_view_content.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DefaultLanguageBottomSheet extends StatefulWidget {
  const DefaultLanguageBottomSheet({super.key});

  @override
  State<DefaultLanguageBottomSheet> createState() =>
      _DefaultLanguageBottomSheetState();
}

class _DefaultLanguageBottomSheetState
    extends State<DefaultLanguageBottomSheet> {
  late TranslationLanguage _sourceLanguage;
  late TranslationLanguage _targetLanguage;

  @override
  void initState() {
    super.initState();
    final translationState = context.read<TranslationViewModel>().state;
    _sourceLanguage = translationState.sourceLanguage ?? .english;
    _targetLanguage = translationState.targetLanguage;
  }

  void _handleSourceChanged(TranslationLanguage language) {
    setState(() => _sourceLanguage = language);
  }

  void _handleTargetChanged(TranslationLanguage language) {
    setState(() => _targetLanguage = language);
  }

  void _handleSwap() {
    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultLanguageBottomSheetViewContent(
      sourceLanguage: _sourceLanguage,
      targetLanguage: _targetLanguage,
      onSourceChanged: _handleSourceChanged,
      onTargetChanged: _handleTargetChanged,
      onSwap: _handleSwap,
      onCancel: () => Navigator.pop(context),
      onSave: () {
        context.read<TranslationViewModel>().setLanguages(
          _sourceLanguage,
          _targetLanguage,
        );
        Navigator.pop(context);
      },
    );
  }
}
