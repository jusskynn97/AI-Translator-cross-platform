import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

class DocumentationState extends BaseState {
  const DocumentationState({
    super.status = .initial,
    super.errorMessage,
    this.actionStatus = .initial,
    this.selectedFile,
    this.translatedText = '',
    this.targetCode = '',
    this.progress = 0,
    this.onDevice = false,
    this.translatedFile,
  });

  final ActionStatus actionStatus;
  final String translatedText, targetCode;
  final double progress;
  final bool onDevice;
  final DocumentFile? selectedFile;
  final DocumentFile? translatedFile;

  @override
  DocumentationState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    ActionStatus? actionStatus,
    String? translatedText,
    String? targetCode,
    double? progress,
    bool? onDevice,
    Nullable<DocumentFile>? selectedFile,
    Nullable<DocumentFile>? translatedFile,
  }) {
    return DocumentationState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      actionStatus: actionStatus ?? this.actionStatus,
      translatedText: translatedText ?? this.translatedText,
      targetCode: targetCode ?? this.targetCode,
      progress: progress ?? this.progress,
      onDevice: onDevice ?? this.onDevice,
      selectedFile: selectedFile != null
          ? selectedFile.value
          : this.selectedFile,
      translatedFile: translatedFile != null
          ? translatedFile.value
          : this.translatedFile,
    );
  }
}
