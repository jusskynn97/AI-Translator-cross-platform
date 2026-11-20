import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class CameraNavigator extends BaseNavigator {
  const CameraNavigator({required super.router});

  void goBack() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(RouterEndpoint.home.name);
    }
  }

  void goToHome() {
    router.goNamed(RouterEndpoint.home.name);
  }

  void goToSetting() {
    router.goNamed(RouterEndpoint.setting.name);
  }
}
