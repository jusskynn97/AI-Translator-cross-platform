import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/service/speech_service/offline_speech_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/main.dart' as app;
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_control_footer.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/message_bubble.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Voice manual stop and two Conversation turns use the microphone',
    (tester) async {
      await app.main();
      final home = find.byType(HomeInputSection);
      final skip = find.text('Skip').hitTestable();
      await _wait(
        tester,
        () => home.evaluate().isNotEmpty || skip.evaluate().isNotEmpty,
        'startup',
      );
      if (skip.evaluate().isNotEmpty) await tester.tap(skip);
      await _wait(tester, () => home.evaluate().isNotEmpty, 'home');
      final router = GetIt.I<GoRouter>();
      final viewModel = GetIt.I<TranslationViewModel>();
      final previous = viewModel.state;
      final prefs = GetIt.I<SharedPreferences>();
      final autoSave = prefs.getBool('history_auto_save');
      await prefs.setBool('history_auto_save', false);
      try {
        const offline = bool.fromEnvironment('OFFLINE_VOICE_TEST');
        if (offline) {
          if (!await OfflineSpeechModel.instance.isInstalled()) {
            router.pushNamed(RouterEndpoint.settingOfflinePackage.name);
            final download = find.byTooltip('Download offline speech model');
            await _wait(
              tester,
              () => download.evaluate().isNotEmpty,
              'offline speech download control',
            );
            await tester.ensureVisible(download);
            await tester.tap(download);
            await _wait(
              tester,
              () => find.textContaining('Installed •').evaluate().isNotEmpty,
              'offline speech model installation',
              timeout: const Duration(seconds: 100),
            );
            expect(await OfflineSpeechModel.instance.isInstalled(), isTrue);
          }
          final models = GetIt.I<MlKitTranslationService>();
          for (final code in ['en', 'vi']) {
            final model = models.mapToTranslateLanguage(code)!;
            if (!await models.isModelDownloaded(model)) {
              await models
                  .downloadModel(model)
                  .timeout(const Duration(seconds: 45));
            }
            expect(await models.isModelDownloaded(model), isTrue);
          }
          debugPrint('TRANSLATOR_OFFLINE_VOICE_READY');
          final connectivity = Connectivity();
          final deadline = DateTime.now().add(const Duration(seconds: 20));
          while (!(await connectivity.checkConnectivity()).contains(
            ConnectivityResult.none,
          )) {
            if (DateTime.now().isAfter(deadline)) {
              fail('Device radios are still connected.');
            }
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
        viewModel.clearInputText();
        viewModel.setLanguages(.english, .vietnamese);
        router.goNamed(RouterEndpoint.voice.name);
        final mic = find.byType(VoiceButton);
        await _wait(
          tester,
          () => mic.evaluate().isNotEmpty,
          'Voice microphone',
        );
        await tester.ensureVisible(mic);
        await tester.tap(mic);
        await _wait(
          tester,
          () => find.text('Tap to finish').evaluate().isNotEmpty,
          'microphone to start',
        );
        debugPrint('TRANSLATOR_MIC_VOICE');
        await Future<void>.delayed(const Duration(seconds: 6));
        await tester.pump();
        await tester.ensureVisible(mic);
        await tester.tap(mic);
        await _wait(
          tester,
          () => viewModel.state.translationResult != null,
          'Voice transcript and translation',
        );
        expect(viewModel.state.inputText.toLowerCase(), contains('window'));
        expect(viewModel.state.targetText.toLowerCase(), contains('cửa sổ'));
        if (offline) {
          expect(viewModel.state.translationResult!.onDevice, isTrue);
        }

        router.goNamed(RouterEndpoint.conversation.name);
        await _wait(
          tester,
          () => find.text('Start Translating').evaluate().isNotEmpty,
          'Conversation tab',
        );
        await tester.ensureVisible(find.text('Start Translating'));
        await tester.tap(find.text('Start Translating'));
        final footer = find.byType(ConversationControlFooter);
        await _wait(
          tester,
          () => footer.evaluate().isNotEmpty,
          'Conversation controls',
        );
        await tester.tap(
          find.descendant(of: footer, matching: find.text('SPEAKER A')),
        );
        await _wait(
          tester,
          () => find.text('Listening...').evaluate().isNotEmpty,
          'speaker A to start',
        );
        debugPrint('TRANSLATOR_MIC_SPEAKER_A');
        await _wait(
          tester,
          () => find.byType(MessageBubble).evaluate().length == 1,
          'speaker A turns',
        );
        final first = tester.widget<MessageBubble>(find.byType(MessageBubble));
        expect(first.speaker.name, 'speakerLeft');
        if (offline) expect(first.onDevice, isTrue);
        expect(first.translatedText.toLowerCase(), contains('cửa sổ'));

        await tester.tap(
          find.descendant(of: footer, matching: find.text('SPEAKER B')),
        );
        await _wait(
          tester,
          () => find.text('Listening...').evaluate().isNotEmpty,
          'speaker B to start',
        );
        debugPrint('TRANSLATOR_MIC_SPEAKER_B');
        await _wait(
          tester,
          () => find.byType(MessageBubble).evaluate().length == 2,
          'speaker B turns',
        );
        final second = tester
            .widgetList<MessageBubble>(find.byType(MessageBubble))
            .singleWhere((item) => item.speaker.name == 'speakerRight');
        if (offline) expect(second.onDevice, isTrue);
        expect(
          second.translatedText.toLowerCase(),
          matches(RegExp('movie|cinema|film')),
        );
      } finally {
        viewModel.clearInputText();
        viewModel.setLanguages(
          previous.sourceLanguage,
          previous.targetLanguage,
        );
        if (autoSave == null) {
          await prefs.remove('history_auto_save');
        } else {
          await prefs.setBool('history_auto_save', autoSave);
        }
      }
    },
  );
}

Future<void> _wait(
  WidgetTester tester,
  bool Function() ready,
  String message, {
  Duration timeout = const Duration(seconds: 45),
}) async {
  final end = DateTime.now().add(timeout);
  while (!ready()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for $message.');
    await tester.pump(const Duration(milliseconds: 100));
  }
}
