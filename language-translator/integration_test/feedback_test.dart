import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/main.dart' as app;
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/feedback/feedback_page.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_view_content.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'home_online_translation_test.dart' show pumpUntil;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Feedback submits with or without email and preserves the draft on loss of transport',
    (tester) async {
      const run = String.fromEnvironment('FEEDBACK_TEST_RUN');
      expect(run, isNotEmpty);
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
        'app startup',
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
        tester
            .widget<CommonAppBar>(
              find.descendant(of: premium, matching: find.byType(CommonAppBar)),
            )
            .onTrailingPressed!
            .call();
        await pumpUntil(tester, () => home.evaluate().isNotEmpty, 'Home');
      }

      final page = find.byType(FeedbackPage);
      Future<FeedbackViewModel> submit(String suffix, {String? email}) async {
        final router = GetIt.I<GoRouter>();
        router.pushNamed(RouterEndpoint.feedback.name);
        await tester.pumpAndSettle();
        final fields = find.descendant(
          of: page,
          matching: find.byType(TextFormField),
        );
        expect(fields, findsNWidgets(2));
        await tester.enterText(fields.at(0), '$run-$suffix');
        if (email != null) await tester.enterText(fields.at(1), email);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final send = find.text('Send feedback');
        await tester.ensureVisible(send);
        final viewModel = tester
            .element(find.byType(FeedbackViewContent))
            .read<FeedbackViewModel>();
        await tester.tap(send);
        await tester.pump();
        return viewModel;
      }

      final withEmail = await submit('email', email: 'feedback@example.com');
      await pumpUntil(
        tester,
        () => withEmail.state.isSuccess || withEmail.state.isFailure,
        'Feedback with email',
      );
      expect(
        withEmail.state.isSuccess,
        isTrue,
        reason: withEmail.state.errorMessage,
      );
      await tester.pumpAndSettle();
      expect(page, findsNothing);

      final withoutEmail = await submit('blank');
      await pumpUntil(
        tester,
        () => withoutEmail.state.isSuccess || withoutEmail.state.isFailure,
        'Feedback without email',
      );
      expect(
        withoutEmail.state.isSuccess,
        isTrue,
        reason: withoutEmail.state.errorMessage,
      );
      await tester.pumpAndSettle();
      expect(page, findsNothing);

      final offline = await submit('offline');
      await pumpUntil(
        tester,
        () => offline.state.isSuccess || offline.state.isFailure,
        'Feedback connection failure',
      );
      expect(offline.state.isFailure, isTrue);
      expect(offline.state.feedbackText, '$run-offline');
      expect(page, findsOneWidget);
    },
  );
}
