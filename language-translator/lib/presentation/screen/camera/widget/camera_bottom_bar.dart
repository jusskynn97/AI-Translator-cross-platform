import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/banner_ad_widget.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CameraBottomBar extends StatelessWidget {
  const CameraBottomBar({super.key, this.isLandscape = false});

  /// Whether the layout is displayed in landscape orientation.
  final bool isLandscape;

  /// Builds the bottom action bar with responsive layout.
  @override
  Widget build(BuildContext context) {
    final children = [
      // 1. Album / Gallery
      _SideActionButton(
        icon: Icons.photo_library_rounded,
        onTap: () {
          final tState = context.read<TranslationViewModel>().state;
          context.read<CameraViewModel>().add(
            CameraGalleryPicked(
              sourceLanguage: tState.sourceLanguage?.code,
              targetLanguage: tState.targetLanguage.code,
            ),
          );
        },
      ),

      // 2. Capture or Retry Button
      const _ShutterCaptureButton(),

      // 3. Flash Toggle
      BlocSelector<CameraViewModel, CameraState, bool>(
        selector: (state) => state.isFlashOn,
        builder: (context, isFlashOn) {
          return _SideActionButton(
            icon: isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            isActive: isFlashOn,
            onTap: () =>
                context.read<CameraViewModel>().add(const CameraFlashToggled()),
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
      child: Column(
        spacing: 8,
        children: [
          RPadding(
            padding: const .fromLTRB(32, 0, 32, 24),
            child: Row(
              mainAxisAlignment: .spaceEvenly,
              crossAxisAlignment: .center,
              children: children,
            ),
          ),

          const BannerAdWidget(adSize: .banner),
        ],
      ),
    );
  }
}

/// Animated shutter / retry button with scale down effect on press.
class _ShutterCaptureButton extends StatefulWidget {
  /// Creates a [_ShutterCaptureButton].
  const _ShutterCaptureButton();

  /// Creates the state for [_ShutterCaptureButton].
  @override
  State<_ShutterCaptureButton> createState() => _ShutterCaptureButtonState();
}

/// State managing press animations and capture/retry triggering.
class _ShutterCaptureButtonState extends State<_ShutterCaptureButton>
    with SingleTickerProviderStateMixin {
  /// Controller animating the press feedback scale.
  late final AnimationController _animController;

  /// Scale tween animation from 1.0 to pressed scale.
  late final Animation<double> _scaleAnimation;

  /// Initializes the animation controller and scale curve.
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

  /// Disposes the animation controller.
  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Triggered when user presses down on shutter button.
  void _onTapDown(TapDownDetails _) {
    _animController.forward();
  }

  /// Triggered when user releases shutter button, firing image capture or retry.
  void _onTapUp(TapUpDetails _) {
    _animController.reverse();
    final cameraViewModel = context.read<CameraViewModel>();
    final isCaptured = cameraViewModel.state.isCaptured;

    if (isCaptured) {
      cameraViewModel.add(const CameraRetryPressed());
    } else {
      final tState = context.read<TranslationViewModel>().state;
      cameraViewModel.add(
        CameraImageCaptured(
          sourceLanguage: tState.sourceLanguage?.code,
          targetLanguage: tState.targetLanguage.code,
        ),
      );
    }
  }

  /// Triggered when tap gesture is cancelled.
  void _onTapCancel() {
    _animController.reverse();
  }

  /// Builds the shutter capture / retry button with active loading indicator.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CameraViewModel, CameraState>(
      buildWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus ||
          previous.isCaptured != current.isCaptured,
      builder: (context, state) {
        final isCapturing = state.isCapturing;
        final isCaptured = state.isCaptured;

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
                    : isCaptured
                    ? const Icon(
                        Icons.refresh_rounded,
                        size: 38,
                        color: AppColorsPalette.blue800,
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
  });

  final IconData icon;

  /// Callback triggered when button is tapped.
  final VoidCallback onTap;

  /// Whether the button is currently in active state (e.g. flash enabled).
  final bool isActive;

  /// Builds the circular action button with interactive styling.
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
