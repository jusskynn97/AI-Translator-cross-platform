import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Extension methods for camerawesome [AnalysisImage].
///
/// Follows the official camerawesome + Google ML Kit integration pattern
/// from `mlkit_utils.dart` in the camerawesome example project.
extension AnalysisImageExtension on awesome.AnalysisImage {
  /// Converts this analysis frame to an [InputImage] for ML Kit processing.
  ///
  /// Uses the format-specific [size] (e.g. [Nv21Image.size]) rather than the
  /// raw [AnalysisImage.width]/[height] fields, because on Android the NV21
  /// frame dimensions may differ from the full sensor size.
  ///
  /// Returns `null` when the current format is not supported (e.g. yuv420/jpeg
  /// on Android — use NV21 via [AnalysisConfig] instead).
  InputImage? toInputImage() {
    try {
      // inputImageRotation maps the camerawesome enum to the MLKit enum by name,
      // which is the correct and concise approach used in the official example.
      return when<InputImage?>(
        // Android: NV21 is the recommended format for ML Kit on Android.
        nv21: (nv21Image) => InputImage.fromBytes(
          bytes: nv21Image.bytes,
          metadata: InputImageMetadata(
            size: nv21Image.size,
            rotation: inputImageRotation,
            format: .nv21,
            bytesPerRow: nv21Image.planes.first.bytesPerRow,
          ),
        ),
        // iOS: BGRA8888 is the native format on iOS (no NV21 support).
        bgra8888: (bgraImage) => InputImage.fromBytes(
          bytes: bgraImage.bytes,
          metadata: InputImageMetadata(
            size: bgraImage.size,
            rotation: inputImageRotation,
            format: .bgra8888,
            bytesPerRow: bgraImage.planes.first.bytesPerRow,
          ),
        ),
        // yuv420 / jpeg are not reliably supported for MLKit coordinate mapping.
        // Configure [AnalysisConfig] to use NV21 on Android or BGRA8888 on iOS.
        yuv420: (_) {
          debugPrint(
            '[AnalysisImageExtension] yuv420 is not supported for MLKit. '
            'Use AndroidAnalysisOptions.nv21() in AnalysisConfig.',
          );
          return null;
        },
        jpeg: (_) {
          debugPrint(
            '[AnalysisImageExtension] jpeg is not supported for MLKit. '
            'Use AndroidAnalysisOptions.nv21() in AnalysisConfig.',
          );
          return null;
        },
      );
    } catch (e) {
      debugPrint('[AnalysisImageExtension] toInputImage error: $e');
      return null;
    }
  }

  /// Converts the frame to JPEG bytes for frozen image display.
  Future<Uint8List?> toJpegBytes() async {
    try {
      final futureBytes = when<Future<Uint8List?>?>(
        nv21: (nv21Image) async {
          final jpeg = await nv21Image.toJpeg();
          return jpeg.bytes;
        },
        bgra8888: (bgraImage) async => bgraImage.bytes,
        jpeg: (jpegImage) async => jpegImage.bytes,
        yuv420: (yuvImage) => null,
      );
      if (futureBytes == null) return null;
      return await futureBytes;
    } catch (e) {
      debugPrint('[AnalysisImageExtension] toJpegBytes error: $e');
      return null;
    }
  }

  /// Maps [InputAnalysisImageRotation] → [InputImageRotation] by enum name.
  ///
  /// Both enums share the same names (rotation0deg, rotation90deg, etc.),
  /// so [byName] is safe and avoids a verbose switch statement.
  InputImageRotation get inputImageRotation =>
      InputImageRotation.values.byName(rotation.name);
}
