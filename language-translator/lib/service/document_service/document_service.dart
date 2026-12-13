import 'dart:convert';
import 'dart:io';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/domain/model/document_translation_output.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:xml/xml.dart';
import 'package:injectable/injectable.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class FileSizeLimitExceededException implements Exception {
  const FileSizeLimitExceededException([this.message]);
  final String? message;
}

@lazySingleton
class DocumentService {
  const DocumentService();

  static const List<String> supportedExtensions = ['pdf', 'docx', 'txt'];
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10MB

  Future<DocumentFile?> pickDocument() async {
    try {
      final platformFile = await FilePicker.pickFile(
        type: .custom,
        allowedExtensions: supportedExtensions,
      );

      if (platformFile == null) {
        return null;
      }

      final path = platformFile.path;
      if (path == null || path.isEmpty) {
        return null;
      }

      final file = File(path);
      final sizeInBytes =
          (await platformFile.length()) ??
          (await file.exists() ? await file.length() : 0);

      if (sizeInBytes >= maxFileSizeBytes) {
        throw const FileSizeLimitExceededException();
      }

      final extension =
          platformFile.extension ??
          (path.contains('.') ? path.split('.').last : '');

      return DocumentFile(
        name: platformFile.name,
        path: path,
        sizeInBytes: sizeInBytes,
        extension: extension,
      );
    } on FileSizeLimitExceededException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  /// Reads selectable PDF text, DOCX paragraphs, or a plain text file.
  Future<String> extractText(String filePath) async {
    final file = File(filePath);
    if (await file.length() >= maxFileSizeBytes) {
      throw const FileSizeLimitExceededException();
    }
    final path = filePath.toLowerCase();
    if (path.endsWith('.pdf')) {
      const channel = MethodChannel('translator/documents');
      return (await channel.invokeMethod<String>('readPdf', filePath) ?? '')
          .trim();
    }
    final bytes = await file.readAsBytes();
    if (path.endsWith('.txt')) {
      try {
        return utf8.decode(bytes).trim();
      } on FormatException {
        return latin1.decode(bytes).trim();
      }
    }
    if (!path.endsWith('.docx')) {
      throw const FormatException('Unsupported document format.');
    }
    final archive = ZipDecoder().decodeBytes(bytes);
    final xml = archive.findFile('word/document.xml');
    if (xml == null || xml.size > 5 * 1024 * 1024) {
      throw const FormatException(
        'The DOCX is invalid or its text is too large.',
      );
    }
    const word = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
    final document = XmlDocument.parse(utf8.decode(xml.content));
    return document
        .findAllElements('p', namespace: word)
        .map(
          (paragraph) => paragraph.descendants
              .whereType<XmlElement>()
              .where(
                (node) =>
                    node.name.namespaceUri == word &&
                    const {'t', 'tab', 'br'}.contains(node.name.local),
              )
              .map(
                (node) => switch (node.name.local) {
                  'tab' => '\t',
                  'br' => '\n',
                  _ => node.innerText,
                },
              )
              .join(),
        )
        .where((paragraph) => paragraph.trim().isNotEmpty)
        .join('\n\n');
  }

  /// Unpacks a translated document bundle returned by the backend and caches
  /// the generated file so the in-app preview can open it.
  Future<DocumentTranslationOutput> saveTranslatedBundle({
    required DocumentFile sourceFile,
    required List<int> bundleBytes,
  }) async {
    late final Archive bundle;
    try {
      bundle = ZipDecoder().decodeBytes(bundleBytes);
    } on Object {
      throw const FormatException('The translated document bundle is invalid.');
    }

    final manifestEntry = bundle.findFile('translation.json');
    final outputEntries = bundle.files
        .where(
          (entry) =>
              !entry.isDirectory &&
              entry.name.toLowerCase().endsWith(
                '.${sourceFile.normalizedExtension}',
              ),
        )
        .toList();
    if (manifestEntry == null || outputEntries.length != 1) {
      throw const FormatException(
        'The translated document bundle is incomplete.',
      );
    }

    late final Map<String, dynamic> manifest;
    try {
      final decoded = jsonDecode(utf8.decode(manifestEntry.content));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException();
      }
      manifest = decoded;
    } on Object {
      throw const FormatException(
        'The translated document metadata is invalid.',
      );
    }

    final sourceText = manifest['sourceText'];
    final translatedText = manifest['translatedText'];
    final sourceLanguage = manifest['sourceLanguage'];
    final targetLanguage = manifest['targetLanguage'];
    if (sourceText is! String ||
        translatedText is! String ||
        sourceLanguage is! String ||
        targetLanguage is! String ||
        translatedText.trim().isEmpty) {
      throw const FormatException(
        'The translated document metadata is incomplete.',
      );
    }

    final outputBytes = outputEntries.single.content;
    if (outputBytes.length >= maxFileSizeBytes) {
      throw const FileSizeLimitExceededException(
        'The translated document is too large to preview.',
      );
    }
    final directory = await getTemporaryDirectory();
    final baseName = sourceFile.name
        .replaceAll('\\', '/')
        .split('/')
        .last
        .replaceFirst(RegExp(r'\.[^.]+$'), '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final outputName =
        '${baseName}_translated.${sourceFile.normalizedExtension}';
    final outputPath =
        '${directory.path}${Platform.pathSeparator}${const Uuid().v4()}_$outputName';
    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(outputBytes, flush: true);

    return DocumentTranslationOutput(
      file: DocumentFile(
        name: outputName,
        path: outputPath,
        sizeInBytes: outputBytes.length,
        extension: sourceFile.normalizedExtension,
      ),
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  /// Opens the file with native system viewer (QuickLook on iOS, default viewer on Android).
  Future<OpenResult> openWithSystemViewer(String filePath) async {
    return OpenFilex.open(filePath);
  }
}
