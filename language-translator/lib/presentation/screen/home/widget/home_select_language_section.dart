import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:flutter/material.dart';

class HomeSelectLanguageSection extends StatelessWidget {
  const HomeSelectLanguageSection({
    super.key,
    this.isLandscape = false,
    this.isTablet = false,
  });

  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return const Center(child: ChangeLanguageBar());
  }
}
