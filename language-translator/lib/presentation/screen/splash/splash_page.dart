import 'package:ai_language_translator/presentation/screen/splash/splash_navigator.dart';
import 'package:ai_language_translator/presentation/screen/splash/widget/splash_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GetIt.I<SplashNavigator>(),
      child: const SplashViewContent(),
    );
  }
}
