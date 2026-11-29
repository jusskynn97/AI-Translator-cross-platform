import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<OnboardingViewModel>(
          lazy: false,
          create: (_) => GetIt.I<OnboardingViewModel>(),
        ),
        RepositoryProvider<OnboardingNavigator>(
          create: (_) => GetIt.I<OnboardingNavigator>(),
        ),
      ],
      child: const OnboardingViewContent(),
    );
  }
}
