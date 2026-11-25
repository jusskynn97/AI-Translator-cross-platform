import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/camera_permission_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/service/camera_service/camera_service.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@injectable
class CameraViewModel extends BaseCubit<CameraState> {
  CameraViewModel(this._cameraService) : super(const CameraState());

  final CameraService _cameraService;
  awesome.CameraState? _awesomeCameraState;

  awesome.CameraState? get awesomeCameraState => _awesomeCameraState;

  void setAwesomeCameraState(awesome.CameraState? cameraState) {
    _awesomeCameraState = cameraState;
  }

  // ─── Permission dialogs ──────────────────────────────────────────────────────

  Future<void> showPermissionDialog(BuildContext context) {
    return DialogUtility.showGeneralModal(
      context: context,
      cornerRadius: 24,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 250),
      child: CameraPermissionDialogContent(
        onYes: () async {
          Navigator.of(context, rootNavigator: true).pop();
          await _cameraService.openSettings();
        },
        onCancel: () {
          Navigator.of(context, rootNavigator: true).pop();
          onPermissionDeclined();
        },
      ),
    );
  }

  // ─── Permission + init flow ──────────────────────────────────────────────────

  /// Called when the camera screen first appears or is opened.
  /// Checks permission status; if not granted, requests it via native popup.
  Future<void> handleInitialCameraPermission(BuildContext context) async {
    final result = await _cameraService.checkPermission();

    switch (result) {
      case .granted:
        emit(
          state.copyWith(
            isPermissionGranted: true,
            isPermissionPermanentlyDenied: false,
            isRequestingPermission: false,
            isInitialized: true,
            status: .success,
          ),
        );

      case .permanentlyDenied:
        emit(
          state.copyWith(
            status: .failure,
            isPermissionGranted: false,
            isPermissionPermanentlyDenied: true,
            isRequestingPermission: false,
            isInitialized: false,
          ),
        );
        if (context.mounted) {
          await showPermissionDialog(context);
        }

      case .denied:
        // Show native OS permission popup.
        emit(state.copyWith(status: .loading, isRequestingPermission: true));
        try {
          final requested = await _cameraService.requestPermission();
          if (requested == .granted) {
            emit(
              state.copyWith(
                isPermissionGranted: true,
                isPermissionPermanentlyDenied: false,
                isRequestingPermission: false,
                isInitialized: true,
                status: .success,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: .failure,
                isPermissionGranted: false,
                isPermissionPermanentlyDenied: requested == .permanentlyDenied,
                isRequestingPermission: false,
                isInitialized: false,
              ),
            );
            if (context.mounted) {
              await showPermissionDialog(context);
            }
          }
        } catch (e) {
          debugPrint('[CameraViewModel] Error requesting permission: $e');
          emit(
            state.copyWith(
              status: .failure,
              isRequestingPermission: false,
              isInitialized: false,
              errorMessage: Nullable(e.toString()),
            ),
          );
        }
    }
  }

  /// Called when returning to the camera screen or app resume.
  /// Only proceeds if permission is already granted – does NOT show any dialog.
  Future<void> checkPermissionAndInit() async {
    if (isClosed) {
      return;
    }
    final result = await _cameraService.checkPermission();
    if (result == .granted) {
      emit(
        state.copyWith(
          isPermissionGranted: true,
          isPermissionPermanentlyDenied: false,
          isRequestingPermission: false,
          isInitialized: true,
          isPaused: false,
          status: .success,
        ),
      );
    }
  }

  /// Pauses the camera preview (e.g. when opening Setting or when app enters background).
  Future<void> pauseCamera() async {
    debugPrint(
      '[CameraViewModel] pauseCamera() called | isClosed: $isClosed | '
      'isPermissionGranted: ${state.isPermissionGranted} | isPaused: ${state.isPaused} | isFlashOn: ${state.isFlashOn}',
    );
    if (isClosed) return;
    final cs = _awesomeCameraState;
    if (cs != null && state.isFlashOn) {
      try {
        await cs.sensorConfig.setFlashMode(awesome.FlashMode.none);
        debugPrint('[CameraViewModel] Flash turned off during pause');
      } catch (e) {
        debugPrint(
          '[CameraViewModel] Error turning off flash during pause: $e',
        );
      }
    }
    emit(state.copyWith(isPaused: true, isFlashOn: false));
    debugPrint('[CameraViewModel] Camera paused ✓ (state.isPaused: true)');
  }

  /// Resumes the camera preview (e.g. when returning from Setting or app foreground).
  Future<void> resumeCamera() async {
    debugPrint(
      '[CameraViewModel] resumeCamera() called | isClosed: $isClosed | '
      'isPermissionGranted: ${state.isPermissionGranted} | isPaused: ${state.isPaused}',
    );
    if (isClosed) return;
    if (state.isPermissionGranted) {
      emit(state.copyWith(isPaused: false));
      debugPrint('[CameraViewModel] Camera resumed ✓ (state.isPaused: false)');
    } else {
      debugPrint(
        '[CameraViewModel] Permission not yet granted, checking permission...',
      );
      await checkPermissionAndInit();
    }
  }

  /// Handle app lifecycle when app goes to background / inactive.
  Future<void> onAppPaused() async {
    debugPrint('[CameraViewModel] onAppPaused() called → pausing camera');
    await pauseCamera();
  }

  /// Handle app lifecycle when app returns to foreground / resumed.
  Future<void> onAppResumed() async {
    debugPrint(
      '[CameraViewModel] onAppResumed() called → checking permission & resuming',
    );
    await checkPermissionAndInit();
  }

  void onPermissionDeclined() {
    debugPrint('[CameraViewModel] onPermissionDeclined() called');
    emit(
      state.copyWith(
        status: .failure,
        isPermissionGranted: false,
        isPermissionPermanentlyDenied: false,
        isRequestingPermission: false,
        isInitialized: false,
        isPaused: false,
      ),
    );
  }

  Future<void> disposeCamera() async {
    debugPrint(
      '[CameraViewModel] disposeCamera() called | isClosed: $isClosed | '
      'awesomeCameraState: $_awesomeCameraState',
    );
    final cs = _awesomeCameraState;
    if (cs != null && state.isFlashOn) {
      try {
        await cs.sensorConfig.setFlashMode(awesome.FlashMode.none);
        debugPrint('[CameraViewModel] Flash turned off during dispose');
      } catch (e) {
        debugPrint(
          '[CameraViewModel] Error turning off flash during dispose: $e',
        );
      }
    }
    _awesomeCameraState = null;
    if (!isClosed) {
      emit(
        state.copyWith(isInitialized: false, isFlashOn: false, isPaused: false),
      );
      debugPrint(
        '[CameraViewModel] Camera disposed ✓ (isInitialized: false, isPaused: false)',
      );
    }
  }

  // ─── Camera actions ───────────────────────────────────────────────────────────

  Future<void> toggleFlash() async {
    final cs = _awesomeCameraState;
    if (cs == null || state.isPaused) {
      return;
    }
    try {
      final nextFlashOn = !state.isFlashOn;
      final flashMode = nextFlashOn
          ? awesome.FlashMode.always
          : awesome.FlashMode.none;
      await cs.sensorConfig.setFlashMode(flashMode);
      emit(state.copyWith(isFlashOn: nextFlashOn));
    } catch (e) {
      debugPrint('[CameraViewModel] Error toggling flash: $e');
    }
  }

  Future<void> captureImage() async {
    final cs = _awesomeCameraState;
    if (cs == null || state.isCapturing || state.isPaused) {
      return;
    }

    if (cs is! awesome.PhotoCameraState) {
      debugPrint(
        '[CameraViewModel] captureImage called but not PhotoCameraState: $cs',
      );
      return;
    }

    try {
      emit(state.copyWith(isCapturing: true));
      final captureResult = await cs.takePhoto();
      String? path;
      captureResult.when(
        single: (singleRequest) {
          path = singleRequest.file?.path;
        },
        multiple: (multipleRequest) {
          path = multipleRequest.fileBySensor.values.firstOrNull?.path;
        },
      );

      if (path != null) {
        emit(
          state.copyWith(
            isCapturing: false,
            capturedImagePath: Nullable(path),
            actionStatus: .success,
          ),
        );
      } else {
        emit(state.copyWith(isCapturing: false));
      }
    } catch (e) {
      debugPrint('[CameraViewModel] Error capturing image: $e');
      emit(
        state.copyWith(
          isCapturing: false,
          status: .failure,
          errorMessage: Nullable(e.toString()),
        ),
      );
    }
  }

  Future<void> pickFromGallery() async {
    final path = await _cameraService.pickFromGallery();
    if (path != null) {
      emit(
        state.copyWith(
          selectedImagePath: Nullable(path),
          actionStatus: .success,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await disposeCamera();
    return super.close();
  }
}
