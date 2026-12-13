import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/foundation.dart';

@immutable
sealed class CameraEvent {
  const CameraEvent();
}

/// Dispatched on screen initial load to check and request camera permission.
final class CameraInitialPermissionChecked extends CameraEvent {
  const CameraInitialPermissionChecked();
}

/// Dispatched when returning to camera screen or foreground to verify permission and init.
final class CameraPermissionCheckedAndInit extends CameraEvent {
  const CameraPermissionCheckedAndInit();
}

/// Dispatched when user declines permission in the permission modal.
final class CameraPermissionDeclined extends CameraEvent {
  const CameraPermissionDeclined();
}

/// Dispatched when user confirms opening app settings from permission modal.
final class CameraSettingsOpened extends CameraEvent {
  const CameraSettingsOpened();
}

/// Dispatched when the permission dialog prompt is dismissed or closed.
final class CameraPermissionPromptDismissed extends CameraEvent {
  const CameraPermissionPromptDismissed();
}

/// Dispatched when app goes to background / inactive, or navigating away.
final class CameraPaused extends CameraEvent {
  const CameraPaused();
}

/// Dispatched when app returns to foreground or screen resumes.
final class CameraResumed extends CameraEvent {
  const CameraResumed();
}

/// Dispatched when leaving the camera screen to release resources.
final class CameraDisposed extends CameraEvent {
  const CameraDisposed();
}

/// Dispatched when toggling the camera flash mode.
final class CameraFlashToggled extends CameraEvent {
  const CameraFlashToggled();
}

/// Dispatched when the shutter button is pressed to capture a photo.
final class CameraImageCaptured extends CameraEvent {
  const CameraImageCaptured({this.sourceLanguage, this.targetLanguage = 'en'});

  final String? sourceLanguage;
  final String targetLanguage;
}

/// Dispatched when picking an image from the photo gallery.
final class CameraGalleryPicked extends CameraEvent {
  const CameraGalleryPicked({this.sourceLanguage, this.targetLanguage = 'en'});

  final String? sourceLanguage;
  final String targetLanguage;
}

/// Dispatched when Camerawesome builder yields a new CameraState.
final class CameraAwesomeStateChanged extends CameraEvent {
  const CameraAwesomeStateChanged(this.cameraState);

  final awesome.CameraState? cameraState;
}

/// Dispatched when user taps the retry button to clear OCR overlay and resume camera.
final class CameraRetryPressed extends CameraEvent {
  const CameraRetryPressed();
}

/// Dispatched when the user presses and holds the capture button.
final class OcrPreviewHoldStarted extends CameraEvent {
  const OcrPreviewHoldStarted();
}

/// Dispatched when the user releases the capture button.
final class OcrPreviewHoldReleased extends CameraEvent {
  const OcrPreviewHoldReleased();
}
