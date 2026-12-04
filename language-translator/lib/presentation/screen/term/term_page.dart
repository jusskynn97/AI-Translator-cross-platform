import 'package:ai_language_translator/presentation/screen/term/term_navigator.dart';
import 'package:ai_language_translator/presentation/screen/term/widget/term_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class TermPage extends StatelessWidget {
  const TermPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TermNavigator>(
      create: (_) => GetIt.I<TermNavigator>(),
      child: const TermViewContent(),
    );
  }
}
