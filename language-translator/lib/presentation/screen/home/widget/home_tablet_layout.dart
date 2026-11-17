import 'package:ai_language_translator/presentation/screen/home/view_model/home_state.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_recent_activity_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_result_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_select_language_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeTabletLayout extends StatelessWidget {
  const HomeTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    return Column(
      mainAxisSize: .max,
      children: [
        SizedBox(
          width: .infinity,
          child: Center(
            child: HomeSelectLanguageSection(
              isLandscape: isLandscape,
              isTablet: true,
            ),
          ),
        ),
        const SizedBox(height: 32),
        BlocBuilder<HomeViewModel, HomeState>(
          builder: (context, state) {
            final homeViewModel = context.read<HomeViewModel>();
            if (!state.shouldShowResult) {
              return HomeInputSection(
                initialText: state.inputText,
                isLandscape: isLandscape,
              );
            }

            return HomeResultSection(
              inputText: state.inputText,
              showInformationCards: homeViewModel.isSingleWord(state.inputText),
              onClearInput: homeViewModel.clearInputText,
              onEditInput: homeViewModel.editInputText,
              isLandscape: isLandscape,
            );
          },
        ),
        const SizedBox(height: 16),
        HomeRecentActivitySection(isLandscape: isLandscape, isTablet: true),
        const SizedBox(height: 16),
      ],
    );
  }
}
