import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

class DocumentationState extends BaseState {
  const DocumentationState({
    super.status = .initial,
    super.errorMessage,
    this.actionStatus = .initial,
  });

  final ActionStatus actionStatus;

  @override
  DocumentationState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    ActionStatus? actionStatus,
  }) {
    return DocumentationState(
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
      actionStatus: actionStatus ?? this.actionStatus,
    );
  }
}
