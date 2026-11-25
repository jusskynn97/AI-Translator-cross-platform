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
  });

  final bool isPermissionGranted;
  final bool isPermissionPermanentlyDenied;
  final bool isRequestingPermission;
  final bool isInitialized;
  final bool isPaused;
  final bool isFlashOn;
  final bool isCapturing;
  final String? capturedImagePath;
  final String? selectedImagePath;
  final ActionStatus actionStatus;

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
    );
  }
}
