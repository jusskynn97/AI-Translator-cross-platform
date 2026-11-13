import 'package:ai_language_translator/presentation/screen/documentation/documentation_navigator.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DocumentationPage extends StatelessWidget {
  const DocumentationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DocumentationViewModel>(
          create: (_) => GetIt.I<DocumentationViewModel>(),
        ),
        RepositoryProvider<DocumentationNavigator>(
          create: (_) => GetIt.I<DocumentationNavigator>(),
        ),
      ],
      child: const DocumentationViewContent(),
    );
  }
}
