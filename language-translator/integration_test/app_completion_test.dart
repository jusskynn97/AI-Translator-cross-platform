import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:ai_language_translator/presentation/screen/history/history_page.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/main.dart' as app;
import 'package:ai_language_translator/local/data_source/history_local_data_source.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_input_section.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/service/ocr_service/ocr_service.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_online_translation_test.dart' show pumpUntil;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Startup, translation history, Premium, PDF, DOCX, TXT and image OCR',
    (tester) async {
      await app.main();
      await tester.pump();
      final home = find.byType(HomeInputSection);
      final skip = find.text('Skip').hitTestable();
      await pumpUntil(
        tester,
        () => home.evaluate().isNotEmpty || skip.evaluate().isNotEmpty,
        'Home or onboarding',
      );
      if (skip.evaluate().isNotEmpty) {
        await tester.tap(skip);
        await pumpUntil(tester, () => home.evaluate().isNotEmpty, 'Home');
      }

      final global = GetIt.I<GlobalViewModel>();
      final translation = GetIt.I<TranslationViewModel>();
      final router = GetIt.I<GoRouter>();
      final prefs = GetIt.I<SharedPreferences>();
      final history = GetIt.I<HistoryLocalDataSource>();
      final work = await Directory.systemTemp.createTemp(
        'translator-completion-',
      );
      const input = 'The blue notebook is on the table.';
      try {
        await prefs.setBool('history_auto_save', true);
        translation.setLanguages(.english, .vietnamese);
        await translation.translate(input);
        expect(translation.state.translationResult?.translatedText, isNotEmpty);
        await pumpUntil(
          tester,
          () =>
              history.getHistoryList().any((item) => item.sourceText == input),
          'translation in local history',
        );
        final item = history.getHistoryList().firstWhere(
          (item) => item.sourceText == input,
        );
        await history.togglePin(item.id);
        expect(
          history
              .getHistoryList()
              .firstWhere((entry) => entry.id == item.id)
              .isPinned,
          isTrue,
        );
        router.pushNamed(RouterEndpoint.history.name);
        await pumpUntil(
          tester,
          () => find
              .descendant(
                of: find.byType(HistoryPage),
                matching: find.text(input),
              )
              .evaluate()
              .isNotEmpty,
          'History screen',
        );
        router.goNamed(RouterEndpoint.home.name);
        await tester.pumpAndSettle();

        await prefs.setBool('history_auto_save', false);
        await translation.translate(
          'Please close the window before you leave.',
        );
        expect(history.getHistoryList(), hasLength(1));

        final files = <File>[
          await File(
            '${work.path}/test.txt',
          ).writeAsString('Close the window.'),
          await _docx(work),
          await _pdf(work),
        ];
        final documents = GetIt.I<DocumentService>();
        for (final file in files) {
          expect(await documents.extractText(file.path), 'Close the window.');
        }

        final document = GetIt.I<DocumentationViewModel>();
        DocumentFile selected(File file) => DocumentFile(
          name: file.uri.pathSegments.last,
          path: file.path,
          extension: file.path.split('.').last,
          sizeInBytes: file.lengthSync(),
        );

        await global.setDemoPremium(false);
        await document.analyzingDocument(selected(files.first));
        expect(document.state.actionStatus.name, 'failure');
        await global.setDemoPremium(true);
        expect(global.isPro, isTrue);
        for (final file in files) {
          await document.analyzingDocument(selected(file));
          expect(
            document.state.translatedText.toLowerCase(),
            contains('cửa sổ'),
            reason: document.state.errorMessage,
          );
        }
        await document.close();

        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
        final painter = TextPainter(
          text: const TextSpan(
            text: 'Close the window.',
            style: TextStyle(
              color: Colors.black,
              fontSize: 56,
              fontFamily: 'Roboto',
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(canvas, const Offset(10, 10));
        final image = await recorder.endRecording().toImage(900, 150);
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        final photo = await File(
          '${work.path}/text.png',
        ).writeAsBytes(png.buffer.asUint8List());
        final recognized = await GetIt.I<OcrService>().processImage(
          photo.path,
          languageCode: 'en',
        );
        expect(
          recognized.blocks.map((block) => block.text).join(' '),
          contains('Close the window'),
        );
        router.goNamed(RouterEndpoint.conversation.name);
        await tester.pumpAndSettle();
        final start = find.text('Start Translating');
        await tester.ensureVisible(start);
        await tester.tap(start);
        await pumpUntil(
          tester,
          () => find.text('Tap a speaker to begin.').evaluate().isNotEmpty,
          'Conversation entry',
        );
        await history.deleteHistoryItem(item.id);
        expect(history.getHistoryList(), isEmpty);
      } finally {
        await history.clearHistory();
        await global.setDemoPremium(false);
        await work.delete(recursive: true);
      }
    },
  );

  testWidgets('ML Kit downloads language models and translates in process', (
    tester,
  ) async {
    final models = GetIt.I<MlKitTranslationService>();
    final vi = models.mapToTranslateLanguage('vi')!;
    final en = models.mapToTranslateLanguage('en')!;
    for (final language in [vi, en]) {
      if (!await models.isModelDownloaded(language)) {
        await models
            .downloadModel(language)
            .timeout(const Duration(seconds: 45));
      }
      expect(await models.isModelDownloaded(language), isTrue);
    }
    final output = await models.translate(
      text: 'Close the window.',
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    );
    expect(output.translatedText.toLowerCase(), contains('cửa sổ'));

    if (const bool.fromEnvironment('REQUIRE_AIRPLANE_TEST')) {
      debugPrint('TRANSLATOR_OFFLINE_TEST_READY');
      final connection = GetIt.I<ConnectivityService>();
      final cutoff = DateTime.now().add(const Duration(seconds: 35));
      while (await connection.isOnline) {
        if (DateTime.now().isAfter(cutoff)) {
          fail('Airplane mode was not enabled.');
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      final repository = GetIt.I<TranslationRepository>();
      final english = await repository.translateText(
        text: 'Ngày mai chúng ta sẽ đi xem phim.',
        targetLanguage: 'en',
      );
      expect(
        english,
        isA<Success<TranslationResult>>(),
        reason: english.toString(),
      );
      final translation = (english as Success<TranslationResult>).data;
      expect(translation.onDevice, isTrue);
      expect(translation.sourceLanguage, 'vi');
      expect(
        translation.translatedText.toLowerCase(),
        matches(RegExp('film|movie|cinema')),
      );
    }
  });
}

Future<File> _docx(Directory dir) async {
  final archive = Archive();
  final xml = utf8.encode(
    '''<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>Close the window.</w:t></w:r></w:p></w:body></w:document>''',
  );
  archive.addFile(ArchiveFile('word/document.xml', xml.length, xml));
  return File(
    '${dir.path}/test.docx',
  ).writeAsBytes(ZipEncoder().encode(archive));
}

Future<File> _pdf(Directory dir) async {
  const stream = 'BT /F1 24 Tf 60 720 Td (Close the window.) Tj ET';
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    '<< /Length ${stream.length} >>\nstream\n$stream\nendstream',
  ];
  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (final (index, object) in objects.indexed) {
    offsets.add(pdf.length);
    pdf.writeln('${index + 1} 0 obj\n$object\nendobj');
  }
  final xref = pdf.length;
  pdf.writeln('xref\n0 6\n0000000000 65535 f ');
  for (final offset in offsets) {
    pdf.writeln('${offset.toString().padLeft(10, '0')} 00000 n ');
  }
  pdf.writeln('trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
  return File('${dir.path}/test.pdf').writeAsString(pdf.toString());
}
