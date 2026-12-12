import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/main.dart' as app;
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/language_selector.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_result_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_header.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition,
  String description,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for $description.');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Home translates EN ↔ VI and detects the source', (tester) async {
    await app.main();
    await tester.pump();
    final input = find.byType(HomeInputSection);
    final premium = find.byType(PremiumUpgradeHeader);
    final skip = find.text('Skip');
    await pumpUntil(
      tester,
      () =>
          input.evaluate().isNotEmpty ||
          premium.evaluate().isNotEmpty ||
          skip.hitTestable().evaluate().isNotEmpty,
      'Home, onboarding, or the Premium screen',
    );
    if (skip.hitTestable().evaluate().isNotEmpty) {
      await tester.tap(skip.hitTestable());
      await pumpUntil(
        tester,
        () => input.evaluate().isNotEmpty || premium.evaluate().isNotEmpty,
        'Home or the Premium screen after onboarding',
      );
    }
    if (premium.evaluate().isNotEmpty) {
      final header = find.descendant(
        of: premium,
        matching: find.byType(CommonAppBar),
      );
      tester.widget<CommonAppBar>(header).onTrailingPressed!.call();
      await pumpUntil(tester, () => input.evaluate().isNotEmpty, 'Home');
    }

    final viewModel = tester.element(input).read<TranslationViewModel>();
    final originalSource = viewModel.state.sourceLanguage;
    final originalTarget = viewModel.state.targetLanguage;
    Future<void> check({
      required TranslationLanguage? source,
      required TranslationLanguage target,
      required String text,
      required String detected,
      required RegExp expected,
    }) async {
      viewModel.clearInputText();
      await tester.pump();
      Future<void> select(
        LanguageType type,
        TranslationLanguage? language,
      ) async {
        final finder = find.byWidgetPredicate(
          (widget) => widget is LanguageSelector && widget.selectorType == type,
        );
        final button = find.descendant(
          of: finder,
          matching: find.byType(
            PopupMenuButton<({TranslationLanguage? language})>,
          ),
        );
        tester
            .state<PopupMenuButtonState<({TranslationLanguage? language})>>(
              button,
            )
            .showButtonMenu();
        await tester.pumpAndSettle();
        final label = language?.displayName ?? 'Auto-Detect';
        final item = find.ancestor(
          of: find.text(label),
          matching: find.byType(
            PopupMenuItem<({TranslationLanguage? language})>,
          ),
        );
        expect(
          item,
          findsOneWidget,
          reason: 'Expected $label in the $type menu.',
        );
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      if (viewModel.state.sourceLanguage != source) {
        await select(LanguageType.source, source);
      }
      if (viewModel.state.targetLanguage != target) {
        await select(LanguageType.target, target);
      }
      expect(viewModel.state.sourceLanguage, source);
      expect(viewModel.state.targetLanguage, target);
      await tester.enterText(
        find.descendant(of: input, matching: find.byType(TextField)),
        text,
      );
      await pumpUntil(
        tester,
        () =>
            viewModel.state.translationResult != null ||
            viewModel.state.isFailure,
        'the translation result',
      );
      expect(
        viewModel.state.isSuccess,
        isTrue,
        reason: viewModel.state.errorMessage,
      );
      expect(viewModel.state.translationResult?.sourceLanguage, detected);
      final output = tester.widget<HomeResultSection>(
        find.byType(HomeResultSection),
      );
      expect(output.targetText, matches(expected));
    }

    try {
      await check(
        source: TranslationLanguage.english,
        target: TranslationLanguage.vietnamese,
        text: 'Please close the window before you leave.',
        detected: 'en',
        expected: RegExp('cửa sổ', caseSensitive: false),
      );
      await check(
        source: TranslationLanguage.vietnamese,
        target: TranslationLanguage.english,
        text: 'Ngày mai chúng ta sẽ đi xem phim.',
        detected: 'vi',
        expected: RegExp('movie|cinema|film', caseSensitive: false),
      );
      await check(
        source: null,
        target: TranslationLanguage.english,
        text: 'Ngày mai chúng ta sẽ đi xem phim.',
        detected: 'vi',
        expected: RegExp('movie|cinema|film', caseSensitive: false),
      );
    } finally {
      viewModel.clearInputText();
      viewModel.setSourceLanguage(originalSource);
      viewModel.setTargetLanguage(originalTarget);
      await tester.pump();
    }
  });
}
