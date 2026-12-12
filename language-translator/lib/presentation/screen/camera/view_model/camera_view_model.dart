import 'dart:async';
import 'package:ai_language_translator/domain/repository/history_repository.dart';

import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_event.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_state.dart';
import 'package:ai_language_translator/service/camera_service/camera_service.dart';
import 'package:ai_language_translator/service/ocr_service/ocr_service.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:camerawesome/camerawesome_plugin.dart' as awesome;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

export 'camera_event.dart';
export 'camera_state.dart';

@injectable
class CameraViewModel extends BaseBloc<CameraEvent, CameraState> {
  CameraViewModel(
    this._cameraService,
    this._ocrService,
    this._translationRepository,
    this._history,
  ) : super(const CameraState()) {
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
    on<CameraRetryPressed>(_onRetryPressed);
    on<OcrPreviewHoldStarted>(_onHoldStarted);
    on<OcrPreviewHoldReleased>(_onHoldReleased);
  }

  /// Service for camera permissions and device gallery access.
  final CameraService _cameraService;

  /// Service for text recognition on captured images.
  final OcrService _ocrService;

  /// Repository for block translation endpoint calls.
  final TranslationRepository _translationRepository;
  final HistoryRepository _history;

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

  /// Takes photo using active Camerawesome controller and processes OCR.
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

      final imagePath = path;
      if (imagePath != null) {
        await _processOcrImage(
          path: imagePath,
          emit: emit,
          sourceLanguage: event.sourceLanguage,
          targetLanguage: event.targetLanguage,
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

  /// Picks an image from user's photo gallery and processes OCR.
  Future<void> _onPickFromGallery(
    CameraGalleryPicked event,
    Emitter<CameraState> emit,
  ) async {
    final path = await _cameraService.pickFromGallery();
    if (path != null) {
      await _processOcrImage(
        path: path,
        emit: emit,
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
        isFromGallery: true,
      );
    }
  }

  /// Resets state and resumes live camera preview.
  void _onRetryPressed(CameraRetryPressed event, Emitter<CameraState> emit) {
    emit(
      state.copyWith(
        capturedImagePath: const Nullable(null),
        selectedImagePath: const Nullable(null),
        ocrResult: const Nullable(null),
        imageSize: const Nullable(null),
        actionStatus: .initial,
        previewStatus: .ready,
      ),
    );
  }

  /// Runs OCR text recognition and block translation API request.
  Future<void> _processOcrImage({
    required String path,
    required Emitter<CameraState> emit,
    String? sourceLanguage,
    required String targetLanguage,
    bool isFromGallery = false,
  }) async {
    emit(
      state.copyWith(
        actionStatus: .loading,
        errorMessage: const Nullable(null),
        capturedImagePath: Nullable(path),
        selectedImagePath: isFromGallery
            ? Nullable(path)
            : const Nullable(null),
        previewStatus: .paused,
        ocrResult: const Nullable(null),
      ),
    );

    try {
      final ocrRes = await _ocrService.processImage(
        path,
        languageCode: sourceLanguage,
      );
      if (emit.isDone) return;
      if (ocrRes.blocks.isEmpty) {
        emit(
          state.copyWith(
            actionStatus: .failure,
            errorMessage: const Nullable(
              'No readable text was found in this image.',
            ),
            imageSize: Nullable(ocrRes.imageSize),
            ocrResult: const Nullable(null),
          ),
        );
        return;
      }

      final result = await _translationRepository.translateOcrBlocks(
        blocks: ocrRes.blocks,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      if (emit.isDone) return;
      switch (result) {
        case Success(:final data):
          emit(
            state.copyWith(
              actionStatus: .success,
              imageSize: Nullable(ocrRes.imageSize),
              ocrResult: Nullable(data),
            ),
          );
          unawaited(
            _history.recordTranslation(
              source: data.sourceLanguage ?? sourceLanguage ?? 'auto',
              target: data.targetLanguage ?? targetLanguage,
              original: data.blocks.map((block) => block.sourceText).join('\n'),
              translated: data.blocks
                  .map((block) => block.translatedText)
                  .join('\n'),
              onDevice: data.provider == 'mlkit',
            ),
          );
        case Error(:final error):
          debugPrint('[CameraViewModel] Error translating OCR blocks: $error');
          emit(
            state.copyWith(
              actionStatus: .failure,
              imageSize: Nullable(ocrRes.imageSize),
              errorMessage: Nullable(error.toString()),
            ),
          );
      }
    } catch (e) {
      debugPrint('[CameraViewModel] Exception in OCR pipeline: $e');
      emit(
        state.copyWith(
          actionStatus: .failure,
          errorMessage: Nullable(e.toString()),
        ),
      );
    }
  }

  /// When start hold ChangeLanguageBar will disappeared
  void _onHoldStarted(OcrPreviewHoldStarted event, Emitter<CameraState> emit) {
    emit(state.copyWith(isHolding: true));
  }

  /// When release hold ChangeLanguageBar will appeared
  void _onHoldReleased(
    OcrPreviewHoldReleased event,
    Emitter<CameraState> emit,
  ) {
    emit(state.copyWith(isHolding: false));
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
