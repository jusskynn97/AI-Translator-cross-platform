import 'package:ai_language_translator/domain/model/ocr_text_block.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_event.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/service/camera_service/camera_service.dart';
import 'package:ai_language_translator/service/ocr_service/ocr_service.dart';
import 'package:ai_language_translator/utility/extension/analysis_image_extension.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'camera_event.dart';
export 'camera_state.dart';

@injectable
class CameraViewModel extends BaseBloc<CameraEvent, CameraState> {
  CameraViewModel(this._cameraService, this._ocrService)
    : super(const CameraState()) {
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
    on<CameraOcrBlockTapped>(_onOcrBlockTapped);
    on<CameraOcrOverlayDismissed>(_onOcrOverlayDismissed);
  }

  /// Service for camera permissions and device gallery access.
  final CameraService _cameraService;

  /// Service for ML Kit text recognition.
  final OcrService _ocrService;

  /// Current Camerawesome controller state reference.
  awesome.CameraState? _awesomeCameraState;

  /// Exposes the current Camerawesome camera state controller.
  awesome.CameraState? get awesomeCameraState => _awesomeCameraState;

  /// OCR blocks updated per-frame without triggering a Bloc state rebuild.
  /// Widgets should use [ValueListenableBuilder] to react to changes.
  final ValueNotifier<List<OcrTextBlock>> ocrBlocks = ValueNotifier([]);

  /// Stores the latest raw [AnalysisImage] from Camerawesome for coordinate conversion.
  /// Overlays use this together with [analysisPreview] to call [AnalysisPreview.convertFromImage].
  final ValueNotifier<awesome.AnalysisImage?> lastAnalysisImage = ValueNotifier(
    null,
  );

  /// Stores the [AnalysisPreview] provided by the Camerawesome builder callback.
  /// This contains scale, offset, and sensor info needed for correct coordinate mapping.
  final ValueNotifier<awesome.AnalysisPreview?> analysisPreview = ValueNotifier(
    null,
  );

  /// Prevents concurrent OCR processing of camera frames.
  bool _isProcessingOcr = false;

  // ─── OCR Frame Processing ─────────────────────────────────────────────────

  /// Called from [CameraPreviewWidget.onImageForAnalysis] for each analysis frame.
  ///
  /// Skips if already processing or if camera is paused (e.g., overlay is open).
  Future<void> processAnalysisImage(awesome.AnalysisImage image) async {
    if (_isProcessingOcr || state.previewStatus.isPaused || isClosed) return;
    _isProcessingOcr = true;

    try {
      final inputImage = image.toInputImage();
      if (inputImage == null) return;

      final blocks = await _ocrService.recognize(inputImage);

      if (!isClosed) {
        lastAnalysisImage.value = image;
        ocrBlocks.value = blocks;
      }
    } finally {
      _isProcessingOcr = false;
    }
  }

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
            permissionStatus: .granted,
            previewStatus: .ready,
            showPermissionPrompt: false,
            status: .success,
          ),
        );

      case .permanentlyDenied:
        // Permission permanently denied; show modal prompting user to open settings
        emit(
          state.copyWith(
            status: .failure,
            permissionStatus: .permanentlyDenied,
            previewStatus: .uninitialized,
            showPermissionPrompt: true,
          ),
        );

      case .denied:
        // Permission denied; request permission via native OS dialog
        emit(state.copyWith(status: .loading, permissionStatus: .requesting));
        try {
          final requested = await _cameraService.requestPermission();
          if (requested == .granted) {
            // User granted permission from native dialog
            emit(
              state.copyWith(
                permissionStatus: .granted,
                previewStatus: .ready,
                showPermissionPrompt: false,
                status: .success,
              ),
            );
          } else {
            // User declined or permanently denied
            emit(
              state.copyWith(
                status: .failure,
                permissionStatus: requested == .permanentlyDenied
                    ? .permanentlyDenied
                    : .denied,
                previewStatus: .uninitialized,
                showPermissionPrompt: true,
              ),
            );
          }
        } catch (e) {
          debugPrint('[CameraViewModel] Error requesting permission: $e');
          emit(
            state.copyWith(
              status: .failure,
              permissionStatus: .denied,
              previewStatus: .uninitialized,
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
          permissionStatus: .granted,
          previewStatus: .ready,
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
        permissionStatus: .denied,
        previewStatus: .uninitialized,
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
      'isPermissionGranted: ${state.permissionStatus.isGranted} | isPaused: ${state.previewStatus.isPaused} | isFlashOn: ${state.isFlashOn}',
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
    emit(state.copyWith(previewStatus: .paused, isFlashOn: false));
    debugPrint(
      '[CameraViewModel] Camera paused ✓ (state.previewStatus.isPaused: true)',
    );
  }

  /// Resumes camera preview or checks permission if not granted yet.
  Future<void> _onResumeCamera(
    CameraResumed event,
    Emitter<CameraState> emit,
  ) async {
    debugPrint(
      '[CameraViewModel] resumeCamera() called | isClosed: $isClosed | '
      'isPermissionGranted: ${state.permissionStatus.isGranted} | isPaused: ${state.previewStatus.isPaused}',
    );
    if (isClosed) return;
    // Resume preview if permission is granted, otherwise check permission
    if (state.permissionStatus.isGranted) {
      emit(state.copyWith(previewStatus: .ready));
      debugPrint(
        '[CameraViewModel] Camera resumed ✓ (state.previewStatus.isPaused: false)',
      );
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
      emit(state.copyWith(previewStatus: .uninitialized, isFlashOn: false));
      debugPrint(
        '[CameraViewModel] Camera disposed ✓ (previewStatus: uninitialized)',
      );
    }
  }

  /// Toggles camera flash torch between on and off.
  Future<void> _onToggleFlash(
    CameraFlashToggled event,
    Emitter<CameraState> emit,
  ) async {
    // Prompt for permission if not granted
    if (!state.permissionStatus.isGranted || !state.previewStatus.isReady) {
      emit(state.copyWith(showPermissionPrompt: true));
      return;
    }

    final cs = _awesomeCameraState;
    if (cs == null || state.previewStatus.isPaused) {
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
    if (!state.permissionStatus.isGranted || !state.previewStatus.isReady) {
      emit(state.copyWith(showPermissionPrompt: true));
      return;
    }

    final cs = _awesomeCameraState;
    if (cs == null || state.isCapturing || state.previewStatus.isPaused) {
      return;
    }

    if (cs is! awesome.PhotoCameraState) {
      debugPrint(
        '[CameraViewModel] captureImage called but not PhotoCameraState: $cs',
      );
      return;
    }

    try {
      emit(state.copyWith(actionStatus: .loading));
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
            capturedImagePath: Nullable(path),
            actionStatus: .success,
          ),
        );
      } else {
        emit(state.copyWith(actionStatus: .initial));
      }
    } catch (e) {
      debugPrint('[CameraViewModel] Error capturing image: $e');
      emit(
        state.copyWith(
          actionStatus: .failure,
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

  /// Pauses the camera and stores the tapped OCR block to show the overlay.
  Future<void> _onOcrBlockTapped(
    CameraOcrBlockTapped event,
    Emitter<CameraState> emit,
  ) async {
    if (isClosed) return;
    // Stop OCR processing while overlay is open
    _isProcessingOcr = true;
    emit(
      state.copyWith(
        selectedBlock: Nullable(event.block),
        previewStatus: .paused,
      ),
    );
    debugPrint('[CameraViewModel] OCR block tapped: "${event.block.text}"');
  }

  /// Dismisses the OCR overlay and resumes the camera stream.
  void _onOcrOverlayDismissed(
    CameraOcrOverlayDismissed event,
    Emitter<CameraState> emit,
  ) {
    if (isClosed) return;
    ocrBlocks.value = [];
    _isProcessingOcr = false;
    emit(
      state.copyWith(
        selectedBlock: const Nullable(null),
        previewStatus: .ready,
      ),
    );
    debugPrint('[CameraViewModel] OCR overlay dismissed, camera resumed');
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
    ocrBlocks.dispose();
    lastAnalysisImage.dispose();
    analysisPreview.dispose();
    return super.close();
  }
}
