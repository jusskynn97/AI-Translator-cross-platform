import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class HistoryDetailNavigator extends BaseNavigator {
  const HistoryDetailNavigator({required super.router});
  void goBack() {
    router.pop();
  }
}
