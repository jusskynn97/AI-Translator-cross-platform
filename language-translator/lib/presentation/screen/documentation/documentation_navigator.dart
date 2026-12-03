import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class DocumentationNavigator extends BaseNavigator {
  const DocumentationNavigator({required super.router});

  // TODO: Update function
  void goToSetting() {
    router.pushNamed(RouterEndpoint.setting.name);
  }

  void goToPremiumUpgrade() {
    router.pushNamed(RouterEndpoint.premiumUpgrade.name);
  }
}
