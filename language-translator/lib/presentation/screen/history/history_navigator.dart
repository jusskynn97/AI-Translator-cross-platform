import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';
import 'package:injectable/injectable.dart';

@injectable
class HistoryNavigator extends BaseNavigator {
  const HistoryNavigator({required super.router});
  void goBack() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(RouterEndpoint.setting.name);
    }
  }

  void goToHistoryDetail({HistoryItemModel? item}) {
    router.pushNamed(RouterEndpoint.historyDetail.name, extra: item);
  }
}
