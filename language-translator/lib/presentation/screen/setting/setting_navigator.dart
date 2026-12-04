import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class SettingNavigator extends BaseNavigator {
  const SettingNavigator({required super.router});

  void goBack() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(RouterEndpoint.home.name);
    }
  }

  void goToHistory() {
    router.pushNamed(RouterEndpoint.history.name);
  }

  Future<void> goToSettingTranslationVoice() async {
    await router.pushNamed(RouterEndpoint.settingTranslationVoice.name);
  }

  Future<void> goToSettingPlaybackSpeed() async {
    await router.pushNamed(RouterEndpoint.settingPlaybackSpeed.name);
  }

  void goToSettingOfflinePackage() {
    router.pushNamed(RouterEndpoint.settingOfflinePackage.name);
  }

  void goToTerm() {
    router.pushNamed(RouterEndpoint.term.name);
  }

  void goToPrivacy() {
    router.pushNamed(RouterEndpoint.privacy.name);
  }

  void goToFeedback() {
    router.pushNamed(RouterEndpoint.feedback.name);
  }

  void goToPremiumUpgrade() {
    router.pushNamed(RouterEndpoint.premiumUpgrade.name);
  }
}
