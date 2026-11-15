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
    // Todo: This will remove
    this.originalText =
        'The integration of artificial intelligence into daily professional workflows has fundamentally changed how we approach complex problem-solving.',
    this.translatedText =
        'Việc tích hợp trí tuệ nhân tạo vào quy trình làm việc chuyên nghiệp hằng ngày đã thay đổi căn bản cách chúng ta tiếp cận giải quyết các vấn đề phức tạp.',
    this.sourceName = 'Voice translation',
    this.selectedIssue = .incorrectTranslation,
    this.additionalDetails = '',
  });

  final String originalText;
  final String translatedText;
  final String sourceName;
  final ReportIssueType selectedIssue;
  final String additionalDetails;

  @override
  ReportTranslationResultState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    String? originalText,
    String? translatedText,
    String? sourceName,
    ReportIssueType? selectedIssue,
    String? additionalDetails,
  }) {
    return ReportTranslationResultState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      sourceName: sourceName ?? this.sourceName,
      selectedIssue: selectedIssue ?? this.selectedIssue,
      additionalDetails: additionalDetails ?? this.additionalDetails,
    );
  }
}
