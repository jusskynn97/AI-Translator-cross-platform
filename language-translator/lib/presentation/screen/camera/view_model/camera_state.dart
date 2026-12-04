import 'package:ai_language_translator/domain/model/ocr_text_block.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/camera_permission_status.dart';
import 'package:ai_language_translator/utility/enumeration/camera_preview_status.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class CameraState extends BaseState {
  const CameraState({
    super.status = .initial,
    super.errorMessage,
    this.permissionStatus = .initial,
    this.previewStatus = .uninitialized,
    this.actionStatus = .initial,
    this.isFlashOn = false,
    this.showPermissionPrompt = false,
    this.capturedImagePath,
    this.selectedImagePath,
    this.selectedBlock,
  });

  /// Camera permission status (initial, requesting, granted, denied, permanentlyDenied).
  final CameraPermissionStatus permissionStatus;

  /// Camera preview lifecycle status (uninitialized, ready, paused).
  final CameraPreviewStatus previewStatus;

  /// Status of the last triggered action (e.g. capture or gallery pick).
  final ActionStatus actionStatus;

  /// Whether camera flash / torch is turned on.
  final bool isFlashOn;

  /// Whether to show the custom camera permission dialog.
  final bool showPermissionPrompt;

  /// File path of the captured photo.
  final String? capturedImagePath;

  /// File path of the image selected from gallery.
  final String? selectedImagePath;

  /// The OCR block currently tapped — non-null means overlay is visible and camera is paused.
  final OcrTextBlock? selectedBlock;

  /// Whether camera preview is ready to stream.
  bool get isCameraReady =>
      permissionStatus.isGranted &&
      (previewStatus.isReady || previewStatus.isPaused);

  /// Whether an image capture operation is in progress.
  bool get isCapturing => actionStatus == .loading;

  @override
  CameraState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    CameraPermissionStatus? permissionStatus,
    CameraPreviewStatus? previewStatus,
    ActionStatus? actionStatus,
    bool? isFlashOn,
    bool? showPermissionPrompt,
    Nullable<String>? capturedImagePath,
    Nullable<String>? selectedImagePath,
    Nullable<OcrTextBlock>? selectedBlock,
  }) {
    return CameraState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      previewStatus: previewStatus ?? this.previewStatus,
      actionStatus: actionStatus ?? this.actionStatus,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      showPermissionPrompt: showPermissionPrompt ?? this.showPermissionPrompt,
      capturedImagePath: capturedImagePath == null
          ? this.capturedImagePath
          : capturedImagePath.value,
      selectedImagePath: selectedImagePath == null
          ? this.selectedImagePath
          : selectedImagePath.value,
      selectedBlock: selectedBlock == null
          ? this.selectedBlock
          : selectedBlock.value,
    );
  }
}
