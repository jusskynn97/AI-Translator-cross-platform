import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_state.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';

@injectable
class DocumentationViewModel extends BaseCubit<DocumentationState> {
  DocumentationViewModel() : super(const DocumentationState());

  void setActionStatus(ActionStatus actionStatus) {
    emit(state.copyWith(actionStatus: actionStatus));
  }

  /// Simulate the document analyzing process with a delay
  Future<void> analyzingDocument() async {
    setActionStatus(.loading);
    await Future.delayed(const Duration(seconds: 1));
    setActionStatus(.success);
  }
}
