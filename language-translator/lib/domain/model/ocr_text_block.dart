import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Represents a detected text block from ML Kit OCR with its bounding geometry.
///
/// [boundingBox] is in image coordinate space and must be scaled before rendering.
/// [cornerPoints] are the actual 4 corner points enabling rotated rectangle drawing.
@immutable
final class OcrTextBlock {
  const OcrTextBlock({
    required this.text,
    required this.boundingBox,
    required this.cornerPoints,
  });

  /// The recognised plain text string.
  final String text;

  /// Axis-aligned bounding rectangle in image coordinate space.
  final Rect boundingBox;

  /// The four corner points for a potentially rotated bounding box (image space).
  final List<Point<int>> cornerPoints;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OcrTextBlock &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          boundingBox == other.boundingBox;

  @override
  int get hashCode => Object.hash(text, boundingBox);
}
