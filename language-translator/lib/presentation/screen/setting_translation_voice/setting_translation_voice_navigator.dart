import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class SettingTranslationVoiceNavigator extends BaseNavigator {
  const SettingTranslationVoiceNavigator({required super.router});

  void goBack() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(RouterEndpoint.setting.name);
    }
  }
}
