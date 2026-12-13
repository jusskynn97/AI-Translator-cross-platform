import 'dart:io';
import 'dart:ui' as ui;
import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

@lazySingleton
class OcrService {
  OcrService();

  Future<({List<OcrBlockRequestDto> blocks, ui.Size imageSize})> processImage(
    String imagePath, {String? languageCode}
  ) async {
    final file = File(imagePath);
    final bytes = await file.readAsBytes();

    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return (blocks: const <OcrBlockRequestDto>[], imageSize: ui.Size.zero);
    }

    final baked = img.bakeOrientation(decoded);

    final imageSize = ui.Size(baked.width.toDouble(), baked.height.toDouble());

    final tempDir = await getTemporaryDirectory();
    final workDir = await tempDir.createTemp('ocr_');
    final tempFile = File('${workDir.path}/image.jpg');
    final jpgBytes = img.encodeJpg(baked, quality: 90);
    final recognizer = TextRecognizer(script: switch (languageCode) {
      'zh' || 'zh-TW' => .chinese,
      'ja' => .japanese,
      'ko' => .korean,
      'hi' || 'mr' || 'ne' => .devanagiri,
      _ => .latin,
    });
    try {
      await tempFile.writeAsBytes(jpgBytes);
      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognizedText = await recognizer.processImage(inputImage);

      final List<OcrBlockRequestDto> blocks = [];

      for (var i = 0; i < recognizedText.blocks.length; i++) {
        final block = recognizedText.blocks[i];
        final text = block.text.trim();
        if (text.isEmpty) continue;

        final bboxMap = <String, dynamic>{
          'left': block.boundingBox.left,
          'top': block.boundingBox.top,
          'right': block.boundingBox.right,
          'bottom': block.boundingBox.bottom,
          'corner_points': block.cornerPoints
              .map((p) => <String, dynamic>{'x': p.x, 'y': p.y})
              .toList(),
        };

        blocks.add(
          OcrBlockRequestDto(id: i.toString(), text: text, bbox: bboxMap),
        );
      }

      return (blocks: blocks, imageSize: imageSize);
    } finally {
      await recognizer.close();
      await workDir.delete(recursive: true);
    }
  }
}
