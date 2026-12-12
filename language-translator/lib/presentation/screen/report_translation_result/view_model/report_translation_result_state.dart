import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/utility/enumeration/report_issue_type.dart';
import 'package:flutter/foundation.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

@immutable
class ReportTranslationResultState extends BaseState {
  const ReportTranslationResultState({
    super.status = .initial,
    super.errorMessage,
    this.report,
    this.sourceName = 'Text translation',
    this.selectedIssue = .incorrectTranslation,
    this.additionalDetails = '',
  });

  final ({String originalText, TranslationResult result})? report;
  String get originalText => report?.originalText ?? '';
  String get translatedText => report?.result.translatedText ?? '';
  final String sourceName;
  final ReportIssueType selectedIssue;
  final String additionalDetails;

  @override
  ReportTranslationResultState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    ({String originalText, TranslationResult result})? report,
    String? sourceName,
    ReportIssueType? selectedIssue,
    String? additionalDetails,
  }) {
    return ReportTranslationResultState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      report: report ?? this.report,
      sourceName: sourceName ?? this.sourceName,
      selectedIssue: selectedIssue ?? this.selectedIssue,
      additionalDetails: additionalDetails ?? this.additionalDetails,
    );
  }
}
