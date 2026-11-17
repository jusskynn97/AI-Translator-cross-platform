import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/presentation/screen/home/home_navigator.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_view_content.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider(create: (_) => GetIt.I<HomeNavigator>()),
        BlocProvider(create: (_) => GetIt.I<HomeViewModel>()),
      ],
      child: const HomeViewContent(),
    );
  }
}
