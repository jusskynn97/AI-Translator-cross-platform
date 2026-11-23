import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class FeedbackNavigator extends BaseNavigator {
  const FeedbackNavigator({required super.router});

  void goToBack() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(RouterEndpoint.setting.name);
    }
  }
}
