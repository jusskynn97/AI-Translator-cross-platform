import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class SettingOfflinePackageNavigator extends BaseNavigator {
  const SettingOfflinePackageNavigator({required super.router});

  void goBack() {
    router.pop();
  }
}
