import 'package:ai_language_translator/presentation/screen/main/main_navigator.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/main_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GetIt.I<MainNavigator>(),
      child: MainViewContent(navigationShell: navigationShell),
    );
  }
}
