import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/camera_permission_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/service/camera_service/camera_service.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@injectable
class CameraViewModel extends BaseCubit<CameraState> {
  CameraViewModel(this._cameraService) : super(const CameraState()) {
    _cameraService.isCameraTabActive.addListener(_onTabActiveChanged);
  }

  final CameraService _cameraService;

  CameraController? get cameraController => _cameraService.controller;

  void _onTabActiveChanged() {
    if (_cameraService.isCameraTabActive.value) {
      checkPermissionAndInit();
    } else {
      disposeCamera();
    }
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
            isRequestingPermission: true,
            status: .loading,
          ),
        );
        await _initController();

      case .permanentlyDenied:
        emit(
          state.copyWith(
            status: .failure,
            isPermissionGranted: false,
            isPermissionPermanentlyDenied: true,
            isRequestingPermission: false,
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
              ),
            );
            await _initController();
          } else {
            emit(
              state.copyWith(
                status: .failure,
                isPermissionGranted: false,
                isPermissionPermanentlyDenied: requested == .permanentlyDenied,
                isRequestingPermission: false,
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
              errorMessage: Nullable(e.toString()),
            ),
          );
        }
    }
  }

  /// Called when the camera tab becomes visible again (tab switch / app resume).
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
          isRequestingPermission: true,
          status: .loading,
        ),
      );
      await _initController();
    }
  }

  void onPermissionDeclined() {
    emit(
      state.copyWith(
        status: .failure,
        isPermissionGranted: false,
        isPermissionPermanentlyDenied: false,
        isRequestingPermission: false,
        isInitialized: false,
      ),
    );
  }

  // ─── Controller ──────────────────────────────────────────────────────────────

  Future<void> _initController() async {
    try {
      await _cameraService.setupController();
      if (!isClosed) {
        emit(
          state.copyWith(
            status: .success,
            isInitialized: true,
            isPermissionGranted: true,
            isRequestingPermission: false,
            isFlashOn: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('[CameraViewModel] Error initialising controller: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            status: .failure,
            isInitialized: false,
            isRequestingPermission: false,
            errorMessage: Nullable(e.toString()),
          ),
        );
      }
    }
  }

  Future<void> disposeCamera() async {
    await _cameraService.disposeController(flashOn: state.isFlashOn);
    if (!isClosed) {
      emit(state.copyWith(isInitialized: false, isFlashOn: false));
    }
  }

  // ─── Camera actions ───────────────────────────────────────────────────────────

  Future<void> toggleFlash() async {
    if (_cameraService.controller == null ||
        !_cameraService.controller!.value.isInitialized) {
      return;
    }
    try {
      final nextMode = await _cameraService.toggleFlash(
        currentlyOn: state.isFlashOn,
      );
      emit(state.copyWith(isFlashOn: nextMode == .torch));
    } catch (e) {
      debugPrint('[CameraViewModel] Error toggling flash: $e');
    }
  }

  Future<void> captureImage() async {
    if (_cameraService.controller == null ||
        !_cameraService.controller!.value.isInitialized ||
        state.isCapturing) {
      return;
    }

    try {
      emit(state.copyWith(isCapturing: true));
      final path = await _cameraService.capturePhoto();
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
    _cameraService.isCameraTabActive.removeListener(_onTabActiveChanged);
    await disposeCamera();
    return super.close();
  }
}
