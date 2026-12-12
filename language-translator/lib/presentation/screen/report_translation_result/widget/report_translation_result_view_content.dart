import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_navigator.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_state.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_view_model.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_translation_result_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_translation_result_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

class ReportTranslationResultViewContent extends StatelessWidget {
  const ReportTranslationResultViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      ReportTranslationResultViewModel,
      ReportTranslationResultState
    >(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateListener,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: .onDrag,
            padding: const .fromLTRB(20, 24, 20, 32),
            child: ResponsiveBuilder(
              xs: (_) => const ReportTranslationResultMobileLayout(),
              md: (_) => const ReportTranslationResultTabletLayout(),
            ),
          ),
        ),
      ),
    );
  }

  void _onStateListener(
    BuildContext context,
    ReportTranslationResultState state,
  ) {
    if (state.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.report_submitted_success),
          backgroundColor: AppColorsPalette.green500,
        ),
      );
      context.read<ReportTranslationResultNavigator>().pop();
    } else if (state.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.something_went_wrong)),
      );
    }
  }
}
