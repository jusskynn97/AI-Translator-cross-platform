import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/presentation/common/base/base_navigator.dart';

@injectable
class ConversationNavigator extends BaseNavigator {
  const ConversationNavigator({required super.router});

  void goToConversationStarting() {
    router.pushNamed(RouterEndpoint.conversationStarting.name);
  }
}
