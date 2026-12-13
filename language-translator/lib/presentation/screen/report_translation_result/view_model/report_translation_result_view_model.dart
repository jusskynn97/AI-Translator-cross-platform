import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/utility/enumeration/report_issue_type.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_state.dart';

@injectable
class ReportTranslationResultViewModel
    extends BaseCubit<ReportTranslationResultState> {
  ReportTranslationResultViewModel()
    : super(const ReportTranslationResultState());

  void selectIssue(ReportIssueType issue) {
    emit(state.copyWith(selectedIssue: issue));
  }

  void updateAdditionalDetails(String details) {
    emit(state.copyWith(additionalDetails: details));
  }

  void setTranslation(
    ({String originalText, TranslationResult result}) report,
  ) {
    emit(state.copyWith(report: report));
  }

  Future<void> submitReport() async {
    final report = state.report;
    if (report == null || state.isLoading || state.isSuccess) return;
    emit(state.copyWith(status: .loading));
    try {
      await GetIt.I<Dio>(instanceName: 'appDio').post<void>(
        ApiEndpoint.translationReports,
        data: {
          'request_id': report.result.requestId,
          'original_text': report.originalText,
          'translated_text': report.result.translatedText,
          'source_language': report.result.sourceLanguage,
          'target_language': report.result.targetLanguage,
          'issue': state.selectedIssue.name,
          'details': state.additionalDetails.trim(),
        },
      );
      if (!isClosed) emit(state.copyWith(status: .success));
    } on DioException {
      if (!isClosed) emit(state.copyWith(status: .failure));
    }
  }
}
