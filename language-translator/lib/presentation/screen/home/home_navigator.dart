import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class HomeNavigator extends BaseNavigator {
  const HomeNavigator({required super.router});

  // TODO: Update function
  void goToSetting() {
    router.pushNamed(RouterEndpoint.setting.name);
  }

  void goToReportTranslation() {
    router.pushNamed(RouterEndpoint.reportTranslationResult.name);
  }

  void goToSettingTranslationVoice() {
    router.pushNamed(RouterEndpoint.settingTranslationVoice.name);
  }

  void goToHistory() {
    router.pushNamed(RouterEndpoint.history.name);
  }

  void goToFeedBack() {
    router.pushNamed(RouterEndpoint.feedback.name);
  }
}
