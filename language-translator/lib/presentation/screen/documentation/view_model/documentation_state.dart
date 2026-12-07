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
  });

  final ActionStatus actionStatus;
  final DocumentFile? selectedFile;

  @override
  DocumentationState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    ActionStatus? actionStatus,
    Nullable<DocumentFile>? selectedFile,
  }) {
    return DocumentationState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      actionStatus: actionStatus ?? this.actionStatus,
      selectedFile: selectedFile != null
          ? selectedFile.value
          : this.selectedFile,
    );
  }
}
