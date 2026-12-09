import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ocr_translation_result.g.dart';

@immutable
@JsonSerializable(createToJson: false, fieldRename: .snake)
class OcrTranslationResult {
  const OcrTranslationResult({
    this.requestId,
    this.sourceLanguage,
    this.targetLanguage,
    this.provider,
    required this.blocks,
  });

  final String? requestId;
  final String? sourceLanguage;
  final String? targetLanguage;
  final String? provider;
  final List<OcrTranslatedBlock> blocks;

  factory OcrTranslationResult.fromJson(Map<String, dynamic> json) =>
      _$OcrTranslationResultFromJson(json);

  OcrTranslationResult copyWith({
    String? requestId,
    String? sourceLanguage,
    String? targetLanguage,
    String? provider,
    List<OcrTranslatedBlock>? blocks,
  }) {
    return OcrTranslationResult(
      requestId: requestId ?? this.requestId,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      provider: provider ?? this.provider,
      blocks: blocks ?? this.blocks,
    );
  }
}

@immutable
class OcrTranslatedBlock {
  const OcrTranslatedBlock({
    required this.id,
    required this.sourceText,
    required this.translatedText,
    required this.boundingBox,
    required this.cornerPoints,
    required this.rawBboxMap,
  });

  final String id;
  final String sourceText;
  final String translatedText;
  final Rect boundingBox;
  final List<Offset> cornerPoints;
  final Map<String, dynamic> rawBboxMap;

  factory OcrTranslatedBlock.fromBboxMap({
    required String id,
    required String sourceText,
    required String translatedText,
    required Map<String, dynamic> bboxMap,
  }) {
    final left = (bboxMap['left'] as num?)?.toDouble() ?? 0.0;
    final top = (bboxMap['top'] as num?)?.toDouble() ?? 0.0;
    final right = (bboxMap['right'] as num?)?.toDouble() ?? left;
    final bottom = (bboxMap['bottom'] as num?)?.toDouble() ?? top;
    final boundingBox = Rect.fromLTRB(left, top, right, bottom);

    final rawPoints = bboxMap['corner_points'] as List<dynamic>?;
    final List<Offset> points = [];

    if (rawPoints != null && rawPoints.isNotEmpty) {
      for (final pt in rawPoints) {
        if (pt is Map) {
          final x = (pt['x'] as num?)?.toDouble() ?? 0.0;
          final y = (pt['y'] as num?)?.toDouble() ?? 0.0;
          points.add(Offset(x, y));
        }
      }
    }

    if (points.length < 4) {
      points
        ..clear()
        ..add(boundingBox.topLeft)
        ..add(boundingBox.topRight)
        ..add(boundingBox.bottomRight)
        ..add(boundingBox.bottomLeft);
    }

    return OcrTranslatedBlock(
      id: id,
      sourceText: sourceText,
      translatedText: translatedText,
      boundingBox: boundingBox,
      cornerPoints: points,
      rawBboxMap: bboxMap,
    );
  }

  factory OcrTranslatedBlock.fromJson(Map<String, dynamic> json) {
    final bboxMap = (json['bbox'] as Map<String, dynamic>?) ?? {};
    return OcrTranslatedBlock.fromBboxMap(
      id: json['id'] as String,
      sourceText: json['source_text'] as String,
      translatedText: json['translated_text'] as String,
      bboxMap: bboxMap,
    );
  }

  OcrTranslatedBlock copyWith({
    String? id,
    String? sourceText,
    String? translatedText,
    Rect? boundingBox,
    List<Offset>? cornerPoints,
    Map<String, dynamic>? rawBboxMap,
  }) {
    return OcrTranslatedBlock(
      id: id ?? this.id,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      boundingBox: boundingBox ?? this.boundingBox,
      cornerPoints: cornerPoints ?? this.cornerPoints,
      rawBboxMap: rawBboxMap ?? this.rawBboxMap,
    );
  }
}
