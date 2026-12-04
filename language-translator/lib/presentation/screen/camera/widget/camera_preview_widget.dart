import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({super.key, required this.onCameraStateReady});

  /// Callback invoked when the camera sensor state is initialized and ready.
  final ValueChanged<awesome.CameraState> onCameraStateReady;

  /// Builds the custom Camerawesome preview widget with image analysis for OCR.
  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<CameraViewModel>();

    return awesome.CameraAwesomeBuilder.custom(
      saveConfig: awesome.SaveConfig.photo(),
      sensorConfig: awesome.SensorConfig.single(
        sensor: awesome.Sensor.position(awesome.SensorPosition.back),
        flashMode: awesome.FlashMode.none,
        aspectRatio: awesome.CameraAspectRatios.ratio_16_9,
      ),
      previewFit: awesome.CameraPreviewFit.cover,
      previewAlignment: .center,
      // Analyse frames for OCR at a limited FPS to preserve performance.
      onImageForAnalysis: viewModel.processAnalysisImage,
      imageAnalysisConfig: awesome.AnalysisConfig(
        androidOptions: const awesome.AndroidAnalysisOptions.nv21(width: 640),
        maxFramesPerSecond: 8,
        autoStart: true,
      ),
      builder: (cameraState, preview) {
        debugPrint(
          '[CameraPreviewWidget] Camerawesome builder state ready: $cameraState',
        );
        // Store AnalysisPreview for coordinate mapping in OCR overlays.
        // This is needed by AnalysisPreview.convertFromImage() to correctly
        // translate ML Kit image coordinates to canvas/screen coordinates.
        viewModel.analysisPreview.value = preview;
        // Notify parent about the newly initialized Camerawesome controller
        onCameraStateReady(cameraState);
        return const SizedBox.shrink();
      },
    );
  }
}
