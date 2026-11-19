import 'package:ai_language_translator/presentation/screen/conversation/conversation_navigator.dart';
import 'package:ai_language_translator/presentation/screen/conversation/widget/conversation_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class ConversationPage extends StatelessWidget {
  const ConversationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GetIt.I<ConversationNavigator>(),
      child: const ConversationViewContent(),
    );
  }
}
