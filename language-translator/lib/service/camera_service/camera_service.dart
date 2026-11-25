import 'dart:async';

import 'package:ai_language_translator/utility/enumeration/camera_permission_result.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service responsible for:
/// - Checking and requesting camera permission (native).
/// - Opening app settings when permission is permanently denied.
/// - Picking images from device gallery.
///
/// Camera lifecycle and rendering are handled by Camerawesome in the UI layer.
/// UI state remains in [CameraViewModel].
@lazySingleton
class CameraService {
  /// Creates a [CameraService] instance.
  CameraService();

  /// Image picker instance for accessing device photo album.
  final ImagePicker _imagePicker = ImagePicker();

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

  /// Maps [PermissionStatus] from permission_handler to [CameraPermissionResult].
  CameraPermissionResult _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return .granted;
    }
    if (status.isPermanentlyDenied) {
      return .permanentlyDenied;
    }
    return .denied;
  }

  // ─── Gallery ────────────────────────────────────────────────────────────────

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

  /// Disposes camera service resources.
  void dispose() {}
}
