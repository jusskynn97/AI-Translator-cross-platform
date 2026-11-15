import 'package:ai_language_translator/utility/enumeration/report_issue_type.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/widgets.dart';

extension ReportIssueTypeExtension on ReportIssueType {
  String getLabel(BuildContext context) {
    switch (this) {
      case .incorrectTranslation:
        return context.l10n.report_issue_incorrect;
      case .incompleteTranslation:
        return context.l10n.report_issue_incomplete;
      case .wrongLanguageDetected:
        return context.l10n.report_issue_wrong_language;
      case .grammarOrWordingIssue:
        return context.l10n.report_issue_grammar;
      case .audioAndTextDoNotMatch:
        return context.l10n.report_issue_audio_mismatch;
      case .offensiveOrUnsafeContent:
        return context.l10n.report_issue_offensive;
      case .other:
        return context.l10n.report_issue_other;
    }
  }
}
