import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CameraBottomBar extends StatelessWidget {
  const CameraBottomBar({super.key, this.isLandscape = false});

  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    final children = [
      // 1. Album / Gallery
      _SideActionButton(
        icon: Icons.photo_library_rounded,
        tooltip: context.l10n.camera_gallery,
        onTap: () => context.read<CameraViewModel>().pickFromGallery(),
      ),

      // 2. Capture Button with translator_text.webp icon
      const _ShutterCaptureButton(),

      // 3. Flash Toggle
      BlocSelector<CameraViewModel, CameraState, (bool, bool, bool)>(
        selector: (state) =>
            (state.isFlashOn, state.isPermissionGranted, state.isInitialized),
        builder: (context, data) {
          final (isFlashOn, isPermissionGranted, isInitialized) = data;
          return _SideActionButton(
            icon: isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            isActive: isFlashOn,
            tooltip: context.l10n.camera_flash,
            onTap: () {
              if (!isPermissionGranted || !isInitialized) {
                context.read<CameraViewModel>().showPermissionDialog(context);
              } else {
                context.read<CameraViewModel>().toggleFlash();
              }
            },
          );
        },
      ),
    ];

    if (isLandscape) {
      return SafeArea(
        child: Padding(
          padding: .only(
            right: context.w(16),
            top: context.h(24),
            bottom: context.h(24),
          ),
          child: Column(
            mainAxisAlignment: .spaceEvenly,
            crossAxisAlignment: .center,
            children: children,
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: .only(
          left: context.w(32),
          right: context.w(32),
          bottom: context.h(24),
        ),
        child: Row(
          mainAxisAlignment: .spaceEvenly,
          crossAxisAlignment: .center,
          children: children,
        ),
      ),
    );
  }
}

class _ShutterCaptureButton extends StatefulWidget {
  const _ShutterCaptureButton();

  @override
  State<_ShutterCaptureButton> createState() => _ShutterCaptureButtonState();
}

class _ShutterCaptureButtonState extends State<_ShutterCaptureButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _animController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    _animController.reverse();
    final cameraViewModel = context.read<CameraViewModel>();
    if (!cameraViewModel.state.isPermissionGranted ||
        !cameraViewModel.state.isInitialized) {
      cameraViewModel.showPermissionDialog(context);
    } else {
      cameraViewModel.captureImage();
    }
  }

  void _onTapCancel() {
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CameraViewModel, CameraState, bool>(
      selector: (state) => state.isCapturing,
      builder: (context, isCapturing) {
        return GestureDetector(
          onTapDown: isCapturing ? null : _onTapDown,
          onTapUp: isCapturing ? null : _onTapUp,
          onTapCancel: isCapturing ? null : _onTapCancel,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: .circle,
                border: .all(color: AppColorsPalette.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: AppColorsPalette.black.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const .all(4),
              child: Container(
                decoration: const BoxDecoration(
                  shape: .circle,
                  color: AppColorsPalette.white,
                ),
                alignment: .center,
                child: isCapturing
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: AppColorsPalette.blue700,
                          strokeWidth: 3.5,
                        ),
                      )
                    : Image.asset(
                        AssetConstant.icon.translate,
                        width: 38,
                        height: 38,
                        fit: .contain,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SideActionButton extends StatelessWidget {
  const _SideActionButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive
          ? AppColorsPalette.white
          : AppColorsPalette.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          alignment: .center,
          decoration: BoxDecoration(
            shape: .circle,
            border: .all(
              color: isActive
                  ? AppColorsPalette.white
                  : AppColorsPalette.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColorsPalette.white.withValues(alpha: 0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: isActive ? AppColorsPalette.blue800 : AppColorsPalette.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}
