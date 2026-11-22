import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_bottom_bar.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_preview_widget.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_scan_overlay.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_top_bar.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CameraTabletLayout extends StatelessWidget {
  const CameraTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return BlocBuilder<CameraViewModel, CameraState>(
      builder: (context, state) {
        final cameraController = context
            .read<CameraViewModel>()
            .cameraController;

        return Scaffold(
          backgroundColor: AppColorsPalette.black,
          body: Stack(
            fit: .expand,
            children: [
              // 1. Camera Preview or Loading Indicator
              if (state.isInitialized &&
                  cameraController != null &&
                  cameraController.value.isInitialized)
                CameraPreviewWidget(
                  key: ValueKey(cameraController),
                  controller: cameraController,
                )
              else if (state.isRequestingPermission)
                _buildLoading(context),

              // 2. Scan frame and gradients overlay
              const CameraScanOverlay(),

              // 3. Top Bar
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: CameraTopBar(),
              ),

              // 4. Controls: Right column when landscape, Bottom row when portrait
              isLandscape
                  ? const Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: CameraBottomBar(isLandscape: true),
                    )
                  : const Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: CameraBottomBar(),
                    ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoading(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          const CircularProgressIndicator(color: AppColorsPalette.blue800),
          const SizedBox(height: 16),
          Text(
            context.l10n.camera_initializing,
            style: AppTypography.medium.copyWith(
              fontSize: 16,
              color: AppColorsPalette.white,
            ),
          ),
        ],
      ),
    );
  }
}
