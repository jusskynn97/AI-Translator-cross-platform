import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/camera_permission_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

@injectable
class CameraViewModel extends BaseCubit<CameraState> {
  CameraViewModel() : super(const CameraState());

  CameraController? _cameraController;
  CameraController? get cameraController => _cameraController;

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> showPermissionDialog(BuildContext context) {
    return DialogUtility.showGeneralModal(
      context: context,
      cornerRadius: 24,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 250),
      child: CameraPermissionDialogContent(
        onYes: () async {
          Navigator.of(context, rootNavigator: true).pop();
          await initCamera();
        },
        onCancel: () {
          Navigator.of(context, rootNavigator: true).pop();
        },
      ),
    );
  }

  Future<void> checkPermissionAndInit() async {
    final status = await Permission.camera.status;
    if (status.isGranted || status.isLimited) {
      emit(
        state.copyWith(
          isPermissionGranted: true,
          isPermissionPermanentlyDenied: false,
          isRequestingPermission: true,
          status: .loading,
        ),
      );
      await _setupCameraController();
    }
  }

  void onPermissionDeclined() {
    emit(
      state.copyWith(
        status: .failure,
        isPermissionGranted: false,
        isPermissionPermanentlyDenied: false,
        isRequestingPermission: false,
      ),
    );
  }

  Future<void> initCamera() async {
    emit(state.copyWith(status: .loading, isRequestingPermission: true));

    try {
      final permissionStatus = await Permission.camera.request();
      debugPrint(
        '[Camera] Permission.camera.request() result: $permissionStatus',
      );

      if (permissionStatus.isGranted || permissionStatus.isLimited) {
        emit(
          state.copyWith(
            isPermissionGranted: true,
            isPermissionPermanentlyDenied: false,
          ),
        );
        await _setupCameraController();
      } else if (permissionStatus.isPermanentlyDenied) {
        debugPrint('[Camera] Permission is permanently denied');
        emit(
          state.copyWith(
            status: .failure,
            isPermissionGranted: false,
            isPermissionPermanentlyDenied: true,
            isRequestingPermission: false,
          ),
        );
      } else {
        debugPrint('[Camera] Permission was denied: $permissionStatus');
        emit(
          state.copyWith(
            status: .failure,
            isPermissionGranted: false,
            isPermissionPermanentlyDenied: false,
            isRequestingPermission: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('[Camera] Error requesting camera permission: $e');
      emit(
        state.copyWith(
          status: .failure,
          errorMessage: Nullable(e.toString()),
          isRequestingPermission: false,
        ),
      );
    }
  }

  Future<void> _setupCameraController() async {
    try {
      final cameras = await availableCameras();
      debugPrint('[Camera] Available cameras count: ${cameras.length}');
      if (cameras.isEmpty) {
        debugPrint('[Camera] No cameras found on this device/simulator');
        emit(state.copyWith(status: .failure, isRequestingPermission: false));
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == .back,
        orElse: () => cameras.first,
      );

      final oldController = _cameraController;
      _cameraController = null;
      emit(state.copyWith(isInitialized: false));
      if (oldController != null) {
        await oldController.dispose();
      }

      final newController = CameraController(
        backCamera,
        .high,
        enableAudio: false,
        imageFormatGroup: .jpeg,
      );

      await newController.initialize();
      try {
        await newController.setFlashMode(.off);
      } catch (_) {}

      _cameraController = newController;

      emit(
        state.copyWith(
          status: .success,
          isInitialized: true,
          isPermissionGranted: true,
          isRequestingPermission: false,
          isFlashOn: false,
        ),
      );
    } catch (e) {
      debugPrint('Error initializing camera controller: $e');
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

  Future<void> toggleFlash() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final newFlashState = !state.isFlashOn;
      await _cameraController!.setFlashMode(newFlashState ? .torch : .off);
      emit(state.copyWith(isFlashOn: newFlashState));
    } catch (e) {
      debugPrint('Error toggling flash: $e');
    }
  }

  Future<void> captureImage() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        state.isCapturing) {
      return;
    }

    try {
      emit(state.copyWith(isCapturing: true));
      final file = await _cameraController!.takePicture();
      emit(
        state.copyWith(
          isCapturing: false,
          capturedImagePath: Nullable(file.path),
          actionStatus: .success,
        ),
      );
    } catch (e) {
      debugPrint('Error capturing image: $e');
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
    try {
      final file = await _imagePicker.pickImage(
        source: .gallery,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (file != null) {
        emit(
          state.copyWith(
            selectedImagePath: Nullable(file.path),
            actionStatus: .success,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
    }
  }

  @override
  Future<void> close() async {
    await _cameraController?.dispose();
    _cameraController = null;
    return super.close();
  }
}
