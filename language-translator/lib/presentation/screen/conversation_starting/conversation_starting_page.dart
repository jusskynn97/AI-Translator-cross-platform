import 'package:ai_language_translator/presentation/screen/conversation_starting/conversation_starting_navigator.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_starting_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class ConversationStartingPage extends StatelessWidget {
  const ConversationStartingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GetIt.I<ConversationStartingNavigator>(),
      child: const ConversationStartingViewContent(),
    );
  }
}
