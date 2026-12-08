import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class PremiumUpgradeNavigator extends BaseNavigator {
  const PremiumUpgradeNavigator({required super.router});

  void goBack() {
    router.pop();
  }

  void goToHome() {
    router.goNamed(RouterEndpoint.home.name);
  }

  void goToTerm() {
    router.pushNamed(RouterEndpoint.term.name);
  }

  void goToPrivacy() {
    router.pushNamed(RouterEndpoint.privacy.name);
  }
}
