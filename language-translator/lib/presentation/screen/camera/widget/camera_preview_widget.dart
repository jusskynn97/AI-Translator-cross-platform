import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraPreviewWidget extends StatelessWidget {
  const CameraPreviewWidget({super.key, required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final previewSize = controller.value.previewSize;

        if (previewSize == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Camera preview aspect ratio is width/height in landscape orientation
        final previewAspectRatio = previewSize.height / previewSize.width;
        final screenAspectRatio = screenWidth / screenHeight;

        double scale = 1.0;
        if (screenAspectRatio < previewAspectRatio) {
          scale = previewAspectRatio / screenAspectRatio;
        } else {
          scale = screenAspectRatio / previewAspectRatio;
        }

        return ClipRect(
          child: Transform.scale(
            scale: scale,
            alignment: .center,
            child: Center(child: CameraPreview(controller)),
          ),
        );
      },
    );
  }
}
