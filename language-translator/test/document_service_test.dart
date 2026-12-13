import 'dart:convert';
import 'dart:io';

import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory temporaryDirectory;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'translated-file-test',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (_) async => temporaryDirectory.path,
        );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    await temporaryDirectory.delete(recursive: true);
  });

  test(
    'unpacks the translated document and metadata for in-app preview',
    () async {
      final bundle = Archive()
        ..addFile(ArchiveFile.bytes('sample_translated.pdf', [1, 2, 3]))
        ..addFile(
          ArchiveFile.string(
            'translation.json',
            jsonEncode({
              'sourceText': 'Hello',
              'translatedText': 'Xin chào',
              'sourceLanguage': 'en',
              'targetLanguage': 'vi',
            }),
          ),
        );
      final bytes = ZipEncoder().encode(bundle);

      final output = await const DocumentService().saveTranslatedBundle(
        sourceFile: const DocumentFile(
          name: 'sample.pdf',
          path: 'input.pdf',
          sizeInBytes: 3,
          extension: 'pdf',
        ),
        bundleBytes: bytes,
      );

      expect(output.file.name, 'sample_translated.pdf');
      expect(output.file.extension, 'pdf');
      expect(output.translatedText, 'Xin chào');
      expect(await File(output.file.path).readAsBytes(), [1, 2, 3]);
    },
  );
}
