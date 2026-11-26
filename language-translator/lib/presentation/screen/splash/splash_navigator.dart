import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class SplashNavigator extends BaseNavigator {
  const SplashNavigator({required super.router});

  void goToOnboarding() {
    router.goNamed(RouterEndpoint.onboarding.name);
  }
}
