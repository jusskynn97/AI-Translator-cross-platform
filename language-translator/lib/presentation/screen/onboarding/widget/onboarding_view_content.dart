import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_bottom_section.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_first.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_second.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingViewContent extends StatefulWidget {
  const OnboardingViewContent({super.key});

  @override
  State<OnboardingViewContent> createState() => _OnboardingViewContentState();
}

class _OnboardingViewContentState extends State<OnboardingViewContent> {
  late final PageController _pageController;
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OnboardingFirst(onSkip: _completeOnboarding),
      const OnboardingSecond(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => _currentPage.value = index,
                children: pages,
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _currentPage,
              builder: (context, pageIndex, child) {
                return OnboardingBottomSection(
                  currentPage: pageIndex,
                  pageCount: pages.length,
                  pageController: _pageController,
                  onFinish: _completeOnboarding,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    _isCompleting = true;
    final permissions = context.read<OnboardingViewModel>();
    final globalViewModel = context.read<GlobalViewModel>();
    try {
      await permissions.requestAllPermissions();
      if (!mounted) return;
      final saved = await globalViewModel.completeOnboarding();
      if (!mounted) return;

      if (saved) {
        context.read<OnboardingNavigator>().goToHome();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.something_went_wrong)),
        );
      }
    } finally {
      _isCompleting = false;
    }
  }
}
