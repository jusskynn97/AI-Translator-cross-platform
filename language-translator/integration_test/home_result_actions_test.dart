import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/main.dart' as app;
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_header.dart';
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_page.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'home_online_translation_test.dart' show pumpUntil;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Home looks up a real word, copies the translation and submits a report',
    (tester) async {
      const marker = String.fromEnvironment('REPORT_TEST_RUN');
      expect(marker, isNotEmpty);
      await app.main();
      await tester.pump();

      final home = find.byType(HomeInputSection);
      final premium = find.byType(PremiumUpgradeHeader);
      final skip = find.text('Skip').hitTestable();
      await pumpUntil(
        tester,
        () =>
            home.evaluate().isNotEmpty ||
            premium.evaluate().isNotEmpty ||
            skip.evaluate().isNotEmpty,
        'Home or startup screen',
      );
      if (skip.evaluate().isNotEmpty) {
        await tester.tap(skip);
        await pumpUntil(
          tester,
          () => home.evaluate().isNotEmpty || premium.evaluate().isNotEmpty,
          'onboarding to close',
        );
      }
      if (premium.evaluate().isNotEmpty) {
        final header = find.descendant(
          of: premium,
          matching: find.byType(CommonAppBar),
        );
        tester.widget<CommonAppBar>(header).onTrailingPressed!.call();
        await pumpUntil(tester, () => home.evaluate().isNotEmpty, 'Home');
      }

      final viewModel = tester.element(home).read<TranslationViewModel>();
      final previousSource = viewModel.state.sourceLanguage;
      final previousTarget = viewModel.state.targetLanguage;
      final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
      try {
        viewModel.setSourceLanguage(TranslationLanguage.english);
        viewModel.setTargetLanguage(TranslationLanguage.vietnamese);
        await tester.pump();
        await tester.enterText(
          find.descendant(of: home, matching: find.byType(TextField)),
          'book',
        );
        await pumpUntil(
          tester,
          () => viewModel.state.translationResult != null,
          'the real translation',
        );
        final translation = viewModel.state.translationResult!;
        FocusManager.instance.primaryFocus?.unfocus();
        await pumpUntil(
          tester,
          () => find.text('Source: Wiktionary').evaluate().isNotEmpty,
          'Wiktionary',
        );
        final cards = tester
            .widgetList<WordDetailCard>(find.byType(WordDetailCard))
            .toList();
        expect(cards[1].content, translation.translatedText);
        expect(
          cards[2].content,
          isNot(anyOf('book', 'No definition found.', '')),
        );
        expect(cards[0].content, isNot(anyOf('book', 'No example found.', '')));

        final copyIcon = find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  AssetConstant.icon.copyBlue,
        );
        final copy = find.ancestor(
          of: copyIcon,
          matching: find.byType(CommonButton),
        );
        await tester.tap(copy);
        await tester.pump();
        expect(
          (await Clipboard.getData(Clipboard.kTextPlain))?.text,
          translation.translatedText,
        );

        final report = find.byTooltip('Report translation');
        await tester.tap(report);
        await tester.pumpAndSettle();
        final page = find.byType(ReportTranslationResultPage);
        expect(
          tester
              .widget<ReportTranslationResultPage>(page)
              .report
              .result
              .requestId,
          translation.requestId,
        );
        final details = find.descendant(
          of: page,
          matching: find.byType(TextFormField),
        );
        await tester.ensureVisible(details);
        await tester.enterText(details, marker);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final submit = find.text('Submit report');
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await pumpUntil(
          tester,
          () => page.evaluate().isEmpty,
          'report acceptance',
        );
        expect(find.text('Report submitted successfully!'), findsOneWidget);

        for (final (text, language) in [
          ('book', LanguageType.source),
          (translation.translatedText, LanguageType.target),
        ]) {
          final watch = Stopwatch()..start();
          await viewModel.toggleSpeak(text, language);
          debugPrint(
            'Tested TTS ${language.name} in ${watch.elapsedMilliseconds} ms; error: ${viewModel.state.errorMessage}',
          );
        }
      } finally {
        if (clipboard != null) await Clipboard.setData(clipboard);
        viewModel.clearInputText();
        viewModel.setSourceLanguage(previousSource);
        viewModel.setTargetLanguage(previousTarget);
        await tester.pump();
      }
    },
  );
}
