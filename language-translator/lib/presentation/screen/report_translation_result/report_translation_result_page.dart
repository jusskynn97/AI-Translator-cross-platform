import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_navigator.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_view_model.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/widget/report_translation_result_view_content.dart';

class ReportTranslationResultPage extends StatelessWidget {
  const ReportTranslationResultPage({super.key, required this.report});

  final ({String originalText, TranslationResult result}) report;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ReportTranslationResultViewModel>(
          create: (_) =>
              GetIt.I<ReportTranslationResultViewModel>()
                ..setTranslation(report),
        ),
        RepositoryProvider<ReportTranslationResultNavigator>(
          create: (_) => GetIt.I<ReportTranslationResultNavigator>(),
        ),
      ],
      child: const ReportTranslationResultViewContent(),
    );
  }
}
