import 'dart:async';

import 'package:ai_language_translator/application/lifecycle/app_lifecycle_observer.dart';
import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:ai_language_translator/utility/enumeration/camera_permission_result.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service responsible for:
/// - Checking and requesting camera permission (native).
/// - Setting up and disposing [CameraController].
/// - Tracking camera active state automatically via router delegate listener.
/// - Listening to app lifecycle (pause/resume) to automatically manage camera hardware.
/// - Capturing photos and picking images from gallery.
///
/// Does NOT hold any UI state – that remains in [CameraViewModel].
@lazySingleton
class CameraService {
  CameraService(this._lifecycleObserver, this._router) {
    _lifecycleObserver.startObserving();
    _lifecycleSubscription = _lifecycleObserver.onLifecycleChange.listen(
      _handleLifecycleChange,
    );
    _router.routerDelegate.addListener(_onRouteChanged);
  }

  final AppLifecycleObserver _lifecycleObserver;
  final GoRouter _router;
  final ImagePicker _imagePicker = ImagePicker();

  StreamSubscription<AppLifecycleState>? _lifecycleSubscription;

  CameraController? _controller;
  bool _isSettingUp = false;

  /// Holds whether the camera route is currently active.
  final ValueNotifier<bool> isCameraTabActive = ValueNotifier<bool>(false);

  /// The current active [CameraController], if any.
  CameraController? get controller => _controller;

  void _onRouteChanged() {
    try {
      final currentPath = _router.routerDelegate.currentConfiguration.uri.path;
      final isCamera = currentPath == RouterEndpoint.camera.path;
      if (isCameraTabActive.value != isCamera) {
        isCameraTabActive.value = isCamera;
        if (!isCamera) {
          disposeController();
        }
      }
    } catch (_) {}
  }

  void _handleLifecycleChange(AppLifecycleState state) {
    if (state == .resumed) {
      if (isCameraTabActive.value) {
        // Re-trigger active state so listeners (e.g. CameraViewModel) can re-init
        isCameraTabActive.value = false;
        isCameraTabActive.value = true;
      }
    } else if (state == .paused) {
      disposeController();
    }
  }

  // ─── Permission ─────────────────────────────────────────────────────────────

  /// Returns the current camera permission status without requesting it.
  Future<CameraPermissionResult> checkPermission() async {
    final status = await Permission.camera.status;
    return _mapStatus(status);
  }

  /// Requests camera permission via the native OS dialog.
  /// Should only be called when permission is [PermissionStatus.denied].
  Future<CameraPermissionResult> requestPermission() async {
    final status = await Permission.camera.request();
    debugPrint('[CameraService] Permission.camera.request() → $status');
    return _mapStatus(status);
  }

  /// Opens the device's app-settings screen so the user can grant permission.
  Future<void> openSettings() => openAppSettings();

  CameraPermissionResult _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return .granted;
    }
    if (status.isPermanentlyDenied) {
      return .permanentlyDenied;
    }
    return .denied;
  }

  // ─── Controller lifecycle ────────────────────────────────────────────────────

  /// Finds the back camera, creates a new [CameraController], initialises it,
  /// and stores it in [controller].
  ///
  /// Safe against concurrent invocations.
  Future<void> setupController() async {
    if (_isSettingUp) {
      return;
    }
    if (_controller != null && _controller!.value.isInitialized) {
      return;
    }

    _isSettingUp = true;
    try {
      final cameras = await availableCameras();
      debugPrint('[CameraService] Available cameras: ${cameras.length}');

      if (cameras.isEmpty) {
        throw StateError('No cameras found on this device.');
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == .back,
        orElse: () => cameras.first,
      );

      // Dispose any existing controller first.
      await _disposeController();

      final controller = CameraController(
        backCamera,
        .high,
        enableAudio: false,
        imageFormatGroup: .jpeg,
      );

      await controller.initialize();
      try {
        await controller.setFlashMode(.off);
      } catch (_) {}

      _controller = controller;
      debugPrint('[CameraService] CameraController initialised ✓');
    } finally {
      _isSettingUp = false;
    }
  }

  /// Releases camera resources. Safe to call multiple times.
  Future<void> disposeController({bool flashOn = false}) async {
    final controller = _controller;
    _controller = null;
    await _disposeController(controller: controller, flashOn: flashOn);
  }

  Future<void> _disposeController({
    CameraController? controller,
    bool flashOn = false,
  }) async {
    final c = controller ?? _controller;
    if (c == null) {
      return;
    }
    try {
      if (flashOn) {
        try {
          await c.setFlashMode(.off);
        } catch (_) {}
      }
      await c.dispose();
      debugPrint('[CameraService] CameraController disposed ✓');
    } catch (e) {
      debugPrint('[CameraService] Error disposing controller: $e');
    }
  }

  /// Toggle flash mode on the active controller.
  Future<FlashMode> toggleFlash({required bool currentlyOn}) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return .off;
    }
    final next = currentlyOn ? FlashMode.off : FlashMode.torch;
    await c.setFlashMode(next);
    return next;
  }

  // ─── Capture & Gallery ───────────────────────────────────────────────────────

  /// Captures a photo using the active camera controller.
  /// Returns the image file path, or null if camera is not ready.
  Future<String?> capturePhoto() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return null;
    }
    final file = await c.takePicture();
    return file.path;
  }

  /// Picks an image from the device's photo gallery / album.
  /// Returns the selected image file path, or null if cancelled / error.
  Future<String?> pickFromGallery({
    double maxWidth = 1920,
    double maxHeight = 1920,
  }) async {
    try {
      final file = await _imagePicker.pickImage(
        source: .gallery,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );
      return file?.path;
    } catch (e) {
      debugPrint('[CameraService] Error picking from gallery: $e');
      return null;
    }
  }

  void dispose() {
    _router.routerDelegate.removeListener(_onRouteChanged);
    _lifecycleSubscription?.cancel();
  }
}
