import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class SplashNavigator extends BaseNavigator {
  const SplashNavigator({required super.router});

  void goToHome() {
    router.goNamed(RouterEndpoint.home.name);
  }

  void goToOnboarding() {
    router.goNamed(RouterEndpoint.onboarding.name);
  }

  void goToPremiumUpgrade() {
    router.goNamed(RouterEndpoint.home.name);
    router.pushNamed(RouterEndpoint.premiumUpgrade.name);
  }
}
