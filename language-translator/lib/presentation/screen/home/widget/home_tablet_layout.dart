import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/banner_ad_widget.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_recent_activity_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_result_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/extension/string.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeTabletLayout extends StatelessWidget {
  const HomeTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    return Stack(
      clipBehavior: .none,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: .only(
                    left: 20,
                    top: context.h(24) + context.h(50) + 32,
                    right: 20,
                    bottom: MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  child: Column(
                    mainAxisSize: .max,
                    children: [
                      const BannerAdWidget(adSize: .leaderboard),
                      const RSizedBox(height: 16),
                      BlocSelector<
                        TranslationViewModel,
                        TranslationState,
                        (ActionStatus, String, String)
                      >(
                        selector: (state) => (
                          state.actionStatus,
                          state.inputText,
                          state.targetText,
                        ),
                        builder: (context, data) {
                          final (actionStatus, inputText, targetText) = data;
                          final translationViewModel = context
                              .read<TranslationViewModel>();

                          return switch (actionStatus) {
                            .initial => HomeInputSection(
                              initialText: inputText,
                              isLandscape: isLandscape,
                            ),
                            _ => HomeResultSection(
                              inputText: inputText,
                              targetText: targetText,
                              isEditing: actionStatus == .editing,
                              isLoading: actionStatus == .loading,
                              showInformationCards: inputText.isSingleWord,
                              onClearInput: translationViewModel.clearInputText,
                              onEditInput: translationViewModel.editInputText,
                              onChanged:
                                  translationViewModel.onInputTextChanged,
                              isLandscape: isLandscape,
                              isTablet: true,
                            ),
                          };
                        },
                      ),
                      const SizedBox(height: 16),
                      const HomeRecentActivitySection(isTablet: true),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Align(
          alignment: .topCenter,
          child: Column(
            mainAxisSize: .min,
            children: [
              SizedBox(height: context.h(24)),
              Material(
                elevation: 4,
                shadowColor: AppColorsPalette.black.withValues(alpha: 0.15),
                borderRadius: .circular(9999),
                child: const ChangeLanguageBar(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
