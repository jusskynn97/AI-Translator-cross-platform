import 'package:ai_language_translator/domain/model/document_file.dart';

extension DocumentFileExtension on DocumentFile {
  String get formattedSize {
    if (sizeInBytes <= 0) return '0 B';
    if (sizeInBytes < 1024) return '$sizeInBytes B';
    if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (sizeInBytes < 1024 * 1024 * 1024) {
      return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeInBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String get summaryDescription {
    return '$formattedSize • ${normalizedExtension.toUpperCase()}';
  }
}
