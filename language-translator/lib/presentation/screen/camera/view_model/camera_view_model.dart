import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_event.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/service/camera_service/camera_service.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'camera_event.dart';
export 'camera_state.dart';

@injectable
class CameraViewModel extends BaseBloc<CameraEvent, CameraState> {
  CameraViewModel(this._cameraService) : super(const CameraState()) {
    on<CameraInitialPermissionChecked>(_onInitialPermissionChecked);
    on<CameraPermissionCheckedAndInit>(_onCheckPermissionAndInit);
    on<CameraPermissionDeclined>(_onPermissionDeclined);
    on<CameraSettingsOpened>(_onSettingsOpened);
    on<CameraPermissionPromptDismissed>(_onPermissionPromptDismissed);
    on<CameraPaused>(_onPauseCamera);
    on<CameraResumed>(_onResumeCamera);
    on<CameraDisposed>(_onDisposeCamera);
    on<CameraFlashToggled>(_onToggleFlash);
    on<CameraImageCaptured>(_onCaptureImage);
    on<CameraGalleryPicked>(_onPickFromGallery);
    on<CameraAwesomeStateChanged>(_onAwesomeStateChanged);
  }

  /// Service for camera permissions and device gallery access.
  final CameraService _cameraService;

  /// Current Camerawesome controller state reference.
  awesome.CameraState? _awesomeCameraState;

  /// Exposes the current Camerawesome camera state controller.
  awesome.CameraState? get awesomeCameraState => _awesomeCameraState;

  // ─── Event Handlers ──────────────────────────────────────────────────────────

  /// Handles initial permission check on screen load.
  Future<void> _onInitialPermissionChecked(
    CameraInitialPermissionChecked event,
    Emitter<CameraState> emit,
  ) async {
    // Check current permission without prompting user
    final result = await _cameraService.checkPermission();

    switch (result) {
      case .granted:
        // Permission is already granted; mark camera as initialized
        emit(
          state.copyWith(
            isPermissionGranted: true,
            isPermissionPermanentlyDenied: false,
            isRequestingPermission: false,
            isInitialized: true,
            showPermissionPrompt: false,
            status: .success,
          ),
        );

      case .permanentlyDenied:
        // Permission permanently denied; show modal prompting user to open settings
        emit(
          state.copyWith(
            status: .failure,
            isPermissionGranted: false,
            isPermissionPermanentlyDenied: true,
            isRequestingPermission: false,
            isInitialized: false,
            showPermissionPrompt: true,
          ),
        );

      case .denied:
        // Permission denied; request permission via native OS dialog
        emit(state.copyWith(status: .loading, isRequestingPermission: true));
        try {
          final requested = await _cameraService.requestPermission();
          if (requested == .granted) {
            // User granted permission from native dialog
            emit(
              state.copyWith(
                isPermissionGranted: true,
                isPermissionPermanentlyDenied: false,
                isRequestingPermission: false,
                isInitialized: true,
                showPermissionPrompt: false,
                status: .success,
              ),
            );
          } else {
            // User declined or permanently denied
            emit(
              state.copyWith(
                status: .failure,
                isPermissionGranted: false,
                isPermissionPermanentlyDenied: requested == .permanentlyDenied,
                isRequestingPermission: false,
                isInitialized: false,
                showPermissionPrompt: true,
              ),
            );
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

  /// Verifies permission and initializes camera when returning from settings/foreground.
  Future<void> _onCheckPermissionAndInit(
    CameraPermissionCheckedAndInit event,
    Emitter<CameraState> emit,
  ) async {
    if (isClosed) {
      return;
    }
    // Re-check permission status after user returns to the app
    final result = await _cameraService.checkPermission();
    if (result == .granted) {
      emit(
        state.copyWith(
          isPermissionGranted: true,
          isPermissionPermanentlyDenied: false,
          isRequestingPermission: false,
          isInitialized: true,
          isPaused: false,
          showPermissionPrompt: false,
          status: .success,
        ),
      );
    }
  }

  /// Handles user declining permission in the custom permission modal.
  void _onPermissionDeclined(
    CameraPermissionDeclined event,
    Emitter<CameraState> emit,
  ) {
    debugPrint('[CameraViewModel] onPermissionDeclined() called');
    // Reset states and dismiss permission prompt
    emit(
      state.copyWith(
        status: .failure,
        isPermissionGranted: false,
        isPermissionPermanentlyDenied: false,
        isRequestingPermission: false,
        isInitialized: false,
        isPaused: false,
        showPermissionPrompt: false,
      ),
    );
  }

  /// Opens system app settings for user to manually grant permission.
  Future<void> _onSettingsOpened(
    CameraSettingsOpened event,
    Emitter<CameraState> emit,
  ) async {
    // Dismiss the dialog before navigating to settings
    emit(state.copyWith(showPermissionPrompt: false));
    await _cameraService.openSettings();
  }

  /// Dismisses the custom permission prompt modal.
  void _onPermissionPromptDismissed(
    CameraPermissionPromptDismissed event,
    Emitter<CameraState> emit,
  ) {
    emit(state.copyWith(showPermissionPrompt: false));
  }

  /// Pauses camera preview and ensures flash is turned off.
  Future<void> _onPauseCamera(
    CameraPaused event,
    Emitter<CameraState> emit,
  ) async {
    debugPrint(
      '[CameraViewModel] pauseCamera() called | isClosed: $isClosed | '
      'isPermissionGranted: ${state.isPermissionGranted} | isPaused: ${state.isPaused} | isFlashOn: ${state.isFlashOn}',
    );
    if (isClosed) return;
    // Turn off flash if active before pausing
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

  /// Resumes camera preview or checks permission if not granted yet.
  Future<void> _onResumeCamera(
    CameraResumed event,
    Emitter<CameraState> emit,
  ) async {
    debugPrint(
      '[CameraViewModel] resumeCamera() called | isClosed: $isClosed | '
      'isPermissionGranted: ${state.isPermissionGranted} | isPaused: ${state.isPaused}',
    );
    if (isClosed) return;
    // Resume preview if permission is granted, otherwise check permission
    if (state.isPermissionGranted) {
      emit(state.copyWith(isPaused: false));
      debugPrint('[CameraViewModel] Camera resumed ✓ (state.isPaused: false)');
    } else {
      debugPrint(
        '[CameraViewModel] Permission not yet granted, checking permission...',
      );
      add(const CameraPermissionCheckedAndInit());
    }
  }

  /// Releases camera resources and turns off flash when navigating away.
  Future<void> _onDisposeCamera(
    CameraDisposed event,
    Emitter<CameraState> emit,
  ) async {
    debugPrint(
      '[CameraViewModel] disposeCamera() called | isClosed: $isClosed | '
      'awesomeCameraState: $_awesomeCameraState',
    );
    // Ensure flash is disabled before releasing camera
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

  /// Toggles camera flash torch between on and off.
  Future<void> _onToggleFlash(
    CameraFlashToggled event,
    Emitter<CameraState> emit,
  ) async {
    // Prompt for permission if not granted
    if (!state.isPermissionGranted || !state.isInitialized) {
      emit(state.copyWith(showPermissionPrompt: true));
      return;
    }

    final cs = _awesomeCameraState;
    if (cs == null || state.isPaused) {
      return;
    }
    try {
      // Toggle flash mode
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

  /// Takes photo using active Camerawesome controller.
  Future<void> _onCaptureImage(
    CameraImageCaptured event,
    Emitter<CameraState> emit,
  ) async {
    // Prompt for permission if not granted
    if (!state.isPermissionGranted || !state.isInitialized) {
      emit(state.copyWith(showPermissionPrompt: true));
      return;
    }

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
      // Capture photo from camera sensor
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

      // Emit success state with captured photo path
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

  /// Picks an image from user's photo gallery via [_cameraService].
  Future<void> _onPickFromGallery(
    CameraGalleryPicked event,
    Emitter<CameraState> emit,
  ) async {
    // Request image path from gallery picker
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

  /// Updates reference to Camerawesome controller when preview state changes.
  void _onAwesomeStateChanged(
    CameraAwesomeStateChanged event,
    Emitter<CameraState> emit,
  ) {
    _awesomeCameraState = event.cameraState;
  }

  /// Cleans up resources, turns off flash, and closes the bloc.
  @override
  Future<void> close() async {
    // Turn off flash before disposing bloc
    final cs = _awesomeCameraState;
    if (cs != null && state.isFlashOn) {
      try {
        await cs.sensorConfig.setFlashMode(awesome.FlashMode.none);
      } catch (_) {}
    }
    _awesomeCameraState = null;
    return super.close();
  }
}
