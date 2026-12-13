import 'package:ai_language_translator/presentation/common/widget/translation_attribution.dart';
import 'dart:io';
import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/camera/camera_navigator.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_bottom_bar.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_ocr_overlay_widget.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_preview_widget.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_scan_overlay.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/camera_permission_status.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tablet-optimized layout for camera screen supporting portrait and landscape orientations.
class CameraTabletLayout extends StatelessWidget {
  const CameraTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return BlocSelector<
      CameraViewModel,
      CameraState,
      (
        bool,
        bool,
        bool,
        bool,
        String?,
        String?,
        CameraPermissionStatus,
        OcrTranslationResult?,
        Size?,
      )
    >(
      selector: (state) => (
        state.isCaptured,
        state.isCapturing,
        state.isCameraReady,
        state.isHolding,
        state.capturedImagePath,
        state.selectedImagePath,
        state.permissionStatus,
        state.ocrResult,
        state.imageSize,
      ),
      builder: (context, data) {
        final (
          isCaptured,
          isCapturing,
          isCameraReady,
          isHolding,
          capturedImagePath,
          selectedImagePath,
          permissionStatus,
          ocrResult,
          imageSize,
        ) = data;

        final imageFit =
            (isCaptured &&
                capturedImagePath != null &&
                selectedImagePath == null)
            ? BoxFit.cover
            : BoxFit.contain;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: CommonAppBar(
            title: context.l10n.app_title,
            backgroundColor: AppColorsPalette.transparent,
            hasBottomBorder: false,
            foregroundColor: AppColorsPalette.white,
            connectStatus: false,
            onBackPressed: () {
              context.read<CameraViewModel>().add(const CameraDisposed());
              context.read<CameraNavigator>().goBack();
            },
            trailingIcon: Image.asset(
              AssetConstant.icon.settingWhite,
              width: 20,
            ),
            onTrailingPressed: () async {
              context.read<CameraViewModel>().add(const CameraPaused());
              if (!context.mounted) return;
              await context.read<CameraNavigator>().goToSetting();
              if (context.mounted) {
                context.read<CameraViewModel>().add(const CameraResumed());
              }
            },
          ),
          backgroundColor: AppColorsPalette.black,
          body: GestureDetector(
            behavior: .opaque,
            onTapDown: (_) {
              if (isCaptured) {
                context.read<CameraViewModel>().add(
                  const OcrPreviewHoldStarted(),
                );
              }
            },
            onTapUp: (_) {
              if (isCaptured) {
                context.read<CameraViewModel>().add(
                  const OcrPreviewHoldReleased(),
                );
              }
            },
            onTapCancel: () {
              if (isCaptured) {
                context.read<CameraViewModel>().add(
                  const OcrPreviewHoldReleased(),
                );
              }
            },
            child: Stack(
              fit: .expand,
              children: [
                // Captured Photo with OCR Overlay OR Live Camera Preview OR Loading
                if (isCaptured && capturedImagePath != null) ...[
                  Image.file(
                    File(capturedImagePath),
                    fit: imageFit,
                    width: .infinity,
                    height: .infinity,
                  ),
                  CameraOcrOverlayWidget(
                    ocrResult: ocrResult,
                    imageSize: imageSize,
                    fit: imageFit,
                  ),
                  if (ocrResult?.provider == 'mlkit')
                    const Align(
                      alignment: Alignment.bottomCenter,
                      child: TranslationAttribution(),
                    ),
                  if (isCapturing)
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppColorsPalette.white,
                      ),
                    ),
                ] else if (isCameraReady) ...[
                  CameraPreviewWidget(
                    onCameraStateReady: (cameraState) {
                      context.read<CameraViewModel>().add(
                        CameraAwesomeStateChanged(cameraState),
                      );
                    },
                  ),
                ] else if (permissionStatus.isRequesting) ...[
                  _buildLoading(context),
                ],

                // Scan frame and gradients overlay (visible during live preview)
                if (!isCaptured) const CameraScanOverlay(),

                // Top Bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const .symmetric(horizontal: 16, vertical: 12),
                      child: Center(
                        child: !isHolding
                            ? const ChangeLanguageBar()
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),

                // Controls: Right column when landscape, Bottom row when portrait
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
          ),
        );
      },
    );
  }

  /// Builds the loading spinner displayed during camera initialization.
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
