import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class SettingTranslationVoiceNavigator extends BaseNavigator {
  const SettingTranslationVoiceNavigator({required super.router});

  // TODO: Update function
  void goBack() {
    router.pop();
  }
}
