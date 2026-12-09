import 'dart:io';
import 'dart:ui' as ui;
import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

@lazySingleton
class OcrService {
  OcrService() : _textRecognizer = TextRecognizer(script: .latin);

  final TextRecognizer _textRecognizer;

  Future<({List<OcrBlockRequestDto> blocks, ui.Size imageSize})> processImage(
    String imagePath,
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
    final tempFile = File(
      '${tempDir.path}/ocr_normalized_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    final jpgBytes = img.encodeJpg(baked, quality: 90);
    await tempFile.writeAsBytes(jpgBytes);

    try {
      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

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
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    }
  }

  Future<void> dispose() async {
    await _textRecognizer.close();
  }
}
