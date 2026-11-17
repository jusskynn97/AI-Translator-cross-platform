import 'package:ai_language_translator/presentation/screen/home/view_model/home_state.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_recent_activity_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_result_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_select_language_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeMobileLayout extends StatelessWidget {
  const HomeMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .max,
      children: [
        const SizedBox(width: .infinity, child: HomeSelectLanguageSection()),
        const SizedBox(height: 32),
        BlocBuilder<HomeViewModel, HomeState>(
          builder: (context, state) {
            final homeViewModel = context.read<HomeViewModel>();
            if (!state.shouldShowResult) {
              return HomeInputSection(initialText: state.inputText);
            }

            return HomeResultSection(
              inputText: state.inputText,
              showInformationCards: homeViewModel.isSingleWord(state.inputText),
              onClearInput: homeViewModel.clearInputText,
              onEditInput: homeViewModel.editInputText,
            );
          },
        ),
        const SizedBox(height: 16),
        const HomeRecentActivitySection(),
        const SizedBox(height: 16),
      ],
    );
  }
}
