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

  Future<void> submitReport() async {
    emit(state.copyWith(status: .loading));
    await Future.delayed(const Duration(milliseconds: 600));
    emit(state.copyWith(status: .success));
  }
}
