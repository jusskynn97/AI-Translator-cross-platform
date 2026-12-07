import 'dart:convert';
import 'dart:io';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:open_filex/open_filex.dart';

class FileSizeLimitExceededException implements Exception {
  const FileSizeLimitExceededException([this.message]);
  final String? message;
}

@lazySingleton
class DocumentService {
  const DocumentService();

  static const List<String> supportedExtensions = ['pdf', 'docx', 'doc', 'txt'];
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

  /// Extracts readable text from a DOCX or TXT file.
  Future<String> extractText(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return '';
    }

    final lowerPath = filePath.toLowerCase();

    if (lowerPath.endsWith('.txt')) {
      try {
        final bytes = await file.readAsBytes();
        try {
          return utf8.decode(bytes);
        } catch (_) {
          return latin1.decode(bytes);
        }
      } catch (e) {
        return 'Unable to read text file: $e';
      }
    }

    if (lowerPath.endsWith('.docx')) {
      try {
        final bytes = await file.readAsBytes();
        final archive = ZipDecoder().decodeBytes(bytes);
        final documentXmlFile = archive.findFile('word/document.xml');

        if (documentXmlFile == null) {
          return 'No readable document content found.';
        }

        final contentBytes = documentXmlFile.content as List<int>;
        final xmlContent = utf8.decode(contentBytes);

        return _parseDocxXmlToText(xmlContent);
      } catch (e) {
        return 'Unable to extract text from DOCX file: $e';
      }
    }

    return '';
  }

  String _parseDocxXmlToText(String xml) {
    final paragraphRegex = RegExp(r'<w:p[ >](.*?)</w:p>', dotAll: true);
    final textRegex = RegExp(r'<w:t[^>]*>(.*?)</w:t>', dotAll: true);

    final buffer = StringBuffer();
    final paragraphMatches = paragraphRegex.allMatches(xml);

    for (final pMatch in paragraphMatches) {
      final pContent = pMatch.group(1) ?? '';
      final textMatches = textRegex.allMatches(pContent);
      final paragraphBuffer = StringBuffer();

      for (final tMatch in textMatches) {
        final text = tMatch.group(1) ?? '';
        paragraphBuffer.write(_decodeXmlEntities(text));
      }

      final pText = paragraphBuffer.toString().trim();
      if (pText.isNotEmpty) {
        buffer.writeln(pText);
        buffer.writeln();
      }
    }

    final result = buffer.toString().trim();
    return result.isEmpty ? 'No text content found in document.' : result;
  }

  String _decodeXmlEntities(String input) {
    return input
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&apos;', "'");
  }

  /// Opens the file with native system viewer (QuickLook on iOS, default viewer on Android).
  Future<OpenResult> openWithSystemViewer(String filePath) async {
    return OpenFilex.open(filePath);
  }
}
