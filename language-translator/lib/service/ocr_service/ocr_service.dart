import 'dart:math';

import 'package:ai_language_translator/domain/model/ocr_text_block.dart';
import 'package:flutter/material.dart';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:injectable/injectable.dart';

/// Service that wraps Google ML Kit [TextRecognizer] to perform OCR on [InputImage]s.
///
/// Must be disposed when no longer needed to release native resources.
@lazySingleton
class OcrService {
  OcrService() : _recognizer = TextRecognizer(script: .latin);

  final TextRecognizer _recognizer;

  /// Recognises text in [inputImage] and returns a flat list of [OcrTextBlock]s.
  ///
  /// Returns an empty list on error or when no text is found.
  Future<List<OcrTextBlock>> recognize(InputImage inputImage) async {
    try {
      final result = await _recognizer.processImage(inputImage);
      return result.blocks
          .where((block) => block.text.trim().isNotEmpty)
          .map(
            (block) => OcrTextBlock(
              text: block.text.trim(),
              boundingBox: .fromLTRB(
                block.boundingBox.left.toDouble(),
                block.boundingBox.top.toDouble(),
                block.boundingBox.right.toDouble(),
                block.boundingBox.bottom.toDouble(),
              ),
              cornerPoints: block.cornerPoints
                  .map((p) => Point<int>(p.x.toInt(), p.y.toInt()))
                  .toList(),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[OcrService] Recognition error: $e');
      return [];
    }
  }

  /// Releases ML Kit native resources.
  @disposeMethod
  void dispose() {
    _recognizer.close();
  }
}
