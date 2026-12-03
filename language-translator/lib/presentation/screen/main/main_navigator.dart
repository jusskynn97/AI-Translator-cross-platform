import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class MainNavigator extends BaseNavigator {
  const MainNavigator({required super.router});

  void goToSetting() {
    router.pushNamed(RouterEndpoint.setting.name);
  }

  void goToCamera() {
    router.pushNamed(RouterEndpoint.camera.name);
  }

  void goToPremiumUpgrade() {
    router.pushNamed(RouterEndpoint.premiumUpgrade.name);
  }

  void goToBranch(StatefulNavigationShell navigationShell, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
