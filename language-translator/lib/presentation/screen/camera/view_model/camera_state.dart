import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class CameraState extends BaseState {
  const CameraState({
    super.status = .initial,
    super.errorMessage,
    this.isPermissionGranted = false,
    this.isPermissionPermanentlyDenied = false,
    this.isRequestingPermission = false,
    this.isInitialized = false,
    this.isPaused = false,
    this.isFlashOn = false,
    this.isCapturing = false,
    this.capturedImagePath,
    this.selectedImagePath,
    this.actionStatus = .initial,
    this.showPermissionPrompt = false,
  });

  /// Whether camera permission has been granted.
  final bool isPermissionGranted;

  /// Whether camera permission is permanently denied.
  final bool isPermissionPermanentlyDenied;

  /// Whether permission is currently being requested.
  final bool isRequestingPermission;

  /// Whether camera preview is initialized and ready.
  final bool isInitialized;

  /// Whether camera preview is paused (e.g. app inactive or navigating).
  final bool isPaused;

  /// Whether camera flash / torch is turned on.
  final bool isFlashOn;

  /// Whether an image capture operation is in progress.
  final bool isCapturing;

  /// File path of the captured photo.
  final String? capturedImagePath;

  /// File path of the image selected from gallery.
  final String? selectedImagePath;

  /// Status of the last triggered action (e.g. capture or gallery pick).
  final ActionStatus actionStatus;

  /// Whether to show the custom camera permission dialog.
  final bool showPermissionPrompt;

  @override
  CameraState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    bool? isPermissionGranted,
    bool? isPermissionPermanentlyDenied,
    bool? isRequestingPermission,
    bool? isInitialized,
    bool? isPaused,
    bool? isFlashOn,
    bool? isCapturing,
    Nullable<String>? capturedImagePath,
    Nullable<String>? selectedImagePath,
    ActionStatus? actionStatus,
    bool? showPermissionPrompt,
  }) {
    return CameraState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      isPermissionGranted: isPermissionGranted ?? this.isPermissionGranted,
      isPermissionPermanentlyDenied:
          isPermissionPermanentlyDenied ?? this.isPermissionPermanentlyDenied,
      isRequestingPermission:
          isRequestingPermission ?? this.isRequestingPermission,
      isInitialized: isInitialized ?? this.isInitialized,
      isPaused: isPaused ?? this.isPaused,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      isCapturing: isCapturing ?? this.isCapturing,
      capturedImagePath: capturedImagePath == null
          ? this.capturedImagePath
          : capturedImagePath.value,
      selectedImagePath: selectedImagePath == null
          ? this.selectedImagePath
          : selectedImagePath.value,
      actionStatus: actionStatus ?? this.actionStatus,
      showPermissionPrompt: showPermissionPrompt ?? this.showPermissionPrompt,
    );
  }
}
