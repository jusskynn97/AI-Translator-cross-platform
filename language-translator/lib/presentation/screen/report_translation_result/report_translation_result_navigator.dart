import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class ReportTranslationResultNavigator extends BaseNavigator {
  const ReportTranslationResultNavigator({required super.router});

  void pop() {
    if (router.canPop()) {
      router.pop();
    }
  }
}
