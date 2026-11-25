import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/material.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({super.key, required this.onCameraStateReady});

  /// Callback invoked when the camera sensor state is initialized and ready.
  final ValueChanged<awesome.CameraState> onCameraStateReady;

  /// Builds the custom Camerawesome preview widget.
  @override
  Widget build(BuildContext context) {
    return awesome.CameraAwesomeBuilder.custom(
      saveConfig: awesome.SaveConfig.photo(),
      sensorConfig: awesome.SensorConfig.single(
        sensor: awesome.Sensor.position(awesome.SensorPosition.back),
        flashMode: awesome.FlashMode.none,
        aspectRatio: awesome.CameraAspectRatios.ratio_16_9,
      ),
      previewFit: awesome.CameraPreviewFit.cover,
      previewAlignment: .center,
      builder: (cameraState, _) {
        debugPrint(
          '[CameraPreviewWidget] Camerawesome builder state ready: $cameraState',
        );
        // Notify parent about the newly initialized Camerawesome controller
        onCameraStateReady(cameraState);
        return const SizedBox.shrink();
      },
    );
  }
}
