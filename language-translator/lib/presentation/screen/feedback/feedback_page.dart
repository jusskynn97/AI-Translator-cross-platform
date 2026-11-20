import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/presentation/screen/feedback/feedback_navigator.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_view_content.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<FeedbackNavigator>(
          create: (_) => GetIt.instance<FeedbackNavigator>(),
        ),
        BlocProvider<FeedbackViewModel>(
          create: (_) => GetIt.instance<FeedbackViewModel>(),
        ),
      ],
      child: const FeedbackViewContent(),
    );
  }
}
