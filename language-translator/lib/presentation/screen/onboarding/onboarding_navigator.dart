import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class OnboardingNavigator extends BaseNavigator {
  const OnboardingNavigator({required super.router});

  void goToPremiumUpgrade() {
    router.goNamed(RouterEndpoint.home.name);
    router.pushNamed(RouterEndpoint.premiumUpgrade.name);
  }
}
