import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_bottom_section.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_first.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/widget/onboarding_second.dart';
import 'package:flutter/material.dart';

class OnboardingViewContent extends StatefulWidget {
  const OnboardingViewContent({super.key});

  @override
  State<OnboardingViewContent> createState() => _OnboardingViewContentState();
}

class _OnboardingViewContentState extends State<OnboardingViewContent> {
  late final PageController _pageController;
  final ValueNotifier<int> _currentPage = ValueNotifier<int>(0);

  final List<Widget> _pages = const [OnboardingFirst(), OnboardingSecond()];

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
    final pageCount = _pages.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => _currentPage.value = index,
                children: _pages,
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _currentPage,
              builder: (context, pageIndex, child) {
                return OnboardingBottomSection(
                  currentPage: pageIndex,
                  pageCount: pageCount,
                  pageController: _pageController,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
