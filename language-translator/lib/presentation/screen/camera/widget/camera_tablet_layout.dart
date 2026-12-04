import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/camera/camera_navigator.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_bottom_bar.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_preview_widget.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/ocr_bounding_box_overlay.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/ocr_text_overlay.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tablet-optimized layout for camera screen supporting portrait and landscape orientations.
class CameraTabletLayout extends StatelessWidget {
  const CameraTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return BlocBuilder<CameraViewModel, CameraState>(
      builder: (context, state) {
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
          body: Stack(
            fit: .expand,
            children: [
              // 1. Camera Preview or Loading Indicator
              if (state.isCameraReady)
                CameraPreviewWidget(
                  onCameraStateReady: (cameraState) {
                    context.read<CameraViewModel>().add(
                      CameraAwesomeStateChanged(cameraState),
                    );
                  },
                )
              else if (state.permissionStatus.isRequesting)
                _buildLoading(context),

              // 2. Full-screen tap-outside dismiss detector when an OCR block is selected
              if (state.selectedBlock != null)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      context.read<CameraViewModel>().add(
                        const CameraOcrOverlayDismissed(),
                      );
                    },
                    child: const ColoredBox(
                      color: AppColorsPalette.transparent,
                    ),
                  ),
                ),

              // 2. OCR bounding boxes (ValueNotifier-driven, no Bloc rebuild)
              const OcrBoundingBoxOverlay(),

              // 3. OCR text popup (BlocSelector, only rebuilds on selectedBlock change)
              const OcrTextOverlay(),

              // 4. Top gradient for readability
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 180,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: .topCenter,
                        end: .bottomCenter,
                        colors: [
                          AppColorsPalette.black.withValues(alpha: 0.7),
                          AppColorsPalette.black.withValues(alpha: 0.3),
                          AppColorsPalette.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 5. Bottom gradient for readability
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 220,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: .bottomCenter,
                        end: .topCenter,
                        colors: [
                          AppColorsPalette.black.withValues(alpha: 0.8),
                          AppColorsPalette.black.withValues(alpha: 0.4),
                          AppColorsPalette.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 6. Top Bar
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: .symmetric(horizontal: 16, vertical: 12),
                    child: Center(child: ChangeLanguageBar()),
                  ),
                ),
              ),

              // 7. Controls: Right column when landscape, Bottom row when portrait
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
