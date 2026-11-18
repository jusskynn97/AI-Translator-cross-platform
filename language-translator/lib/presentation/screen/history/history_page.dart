import 'package:ai_language_translator/presentation/screen/history/history_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history/widget/history_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<HistoryNavigator>(
          create: (_) => GetIt.instance<HistoryNavigator>(),
        ),
      ],
      child: const HistoryViewContent(),
    );
  }
}
