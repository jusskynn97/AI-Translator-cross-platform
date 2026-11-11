import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => GetIt.I<OnboardingNavigator>(),
      child: const OnboardingViewContent(),
    );
  }
}
