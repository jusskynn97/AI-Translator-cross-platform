import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_state.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@injectable
class DocumentationViewModel extends BaseCubit<DocumentationState> {
  DocumentationViewModel(this._documentService)
    : super(const DocumentationState());

  final DocumentService _documentService;

  void setActionStatus(ActionStatus actionStatus) {
    emit(state.copyWith(actionStatus: actionStatus));
  }

  void setSelectedFile(DocumentFile? file) {
    emit(state.copyWith(selectedFile: Nullable(file)));
  }

  Future<DocumentFile?> pickDocument() async {
    final pickedFile = await _documentService.pickDocument();
    if (pickedFile != null) {
      setSelectedFile(pickedFile);
    }
    return pickedFile;
  }

  void resetState() {
    emit(
      state.copyWith(
        actionStatus: .initial,
        selectedFile: const Nullable(null),
      ),
    );
  }

  /// Simulate the document analyzing process with a delay
  Future<void> analyzingDocument([DocumentFile? file]) async {
    if (file != null) {
      setSelectedFile(file);
    }
    setActionStatus(.loading);
    await Future.delayed(const Duration(seconds: 1));
    setActionStatus(.success);
  }
}
