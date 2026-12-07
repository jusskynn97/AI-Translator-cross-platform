import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class DocumentPreviewNavigator extends BaseNavigator {
  const DocumentPreviewNavigator({required super.router});

  void goBack([bool? result]) {
    router.pop(result);
  }
}
