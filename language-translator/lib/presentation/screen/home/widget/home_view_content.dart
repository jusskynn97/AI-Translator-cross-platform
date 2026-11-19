import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/home/home_navigator.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class HomeViewContent extends StatelessWidget {
  const HomeViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Text(context.l10n.home_title, style: AppTypography.regular),
            const SizedBox(height: 40),
            CommonButton.filled(
              text: 'Go To Setting',
              onPressed: () => context.read<HomeNavigator>().goToSetting(),
            ),
            const SizedBox(height: 40),
            CommonButton.filled(
              text: 'Go To Report Translation',
              onPressed: () =>
                  context.read<HomeNavigator>().goToReportTranslation(),
            ),

            const SizedBox(height: 40),
            CommonButton.filled(
              text: 'Go To Report Translation',
              onPressed: () =>
                  context.read<HomeNavigator>().goToSettingTranslationVoice(),
            ),
            const SizedBox(height: 40),
            CommonButton.filled(
              text: 'Go To History',
              onPressed: () => context.read<HomeNavigator>().goToHistory(),
            ),
            const SizedBox(height: 40),
            CommonButton.filled(
              text: 'Show default language bottom sheet',
              onPressed: () => DialogUtility.showBottomSheetModal(
                context: context,
                child: const DefaultLanguageBottomSheet(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
