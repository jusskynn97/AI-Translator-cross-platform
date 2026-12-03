import 'dart:async';

import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Abstract contract for speech-to-text engines (System Speech, Vosk, Sherpa-ONNX, Whisper, etc.).
///
/// Decouples the UI and [VoiceViewModel] from any specific STT vendor or library.
/// When switching to Vosk or Sherpa-ONNX in the future, simply implement this interface
/// and register the new implementation in the dependency injection container.
abstract class SpeechService {
  /// Returns whether the speech engine is currently listening for audio input.
  bool get isListening;

  /// Returns whether the speech engine is initialized and ready for recognition.
  bool get isAvailable;

  /// Checks and requests microphone and speech permissions from the host OS.
  Future<bool> checkAndRequestPermissions();

  /// Initializes the speech recognition engine.
  Future<bool> initialize({
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  });

  /// Starts listening for speech in the specified [localeId] or language.
  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    void Function(double soundLevel)? onSoundLevelChange,
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  });

  /// Stops listening gracefully and returns the complete recognized transcript.
  Future<String> stopListening();

  /// Cancels speech listening immediately without returning text.
  Future<void> cancelListening();

  /// Maps an app [TranslationLanguage] to the corresponding locale/model identifier.
  String mapLanguageToLocale(TranslationLanguage? language);

  /// Disposes any resources held by the service.
  void dispose();
}

/// Concrete implementation of [SpeechService] backed by the native OS engine
/// via [stt.SpeechToText] (Apple Speech Framework on iOS, Google Speech Recognizer on Android).
@LazySingleton(as: SpeechService)
class SystemSpeechService implements SpeechService {
  SystemSpeechService();

  /// Native speech-to-text instance wrapping OS recognition services.
  final stt.SpeechToText _speechToText = stt.SpeechToText();

  /// Tracks whether the native engine has been initialized successfully.
  bool _isInitialized = false;

  /// Flag indicating whether the user session intends to keep listening.
  /// Used to bridge temporary pauses or system timeouts across reconnections.
  bool _userWantsListening = false;

  /// Buffer for transcripts committed from completed earlier sessions.
  String _accumulatedText = '';

  /// Buffer for the current active listening session's interim transcript.
  String _currentSessionText = '';

  /// Current BCP-47 locale identifier being recognized (e.g. 'en_US', 'vi_VN').
  String _currentLocaleId = 'en_US';

  /// Debounce timer for auto-restarting the engine when encountering silent timeouts.
  Timer? _reconnectTimer;

  /// Cached callback for forwarding real-time partial and final transcripts.
  void Function(String words, bool isFinal)? _resultCallback;

  /// Cached callback for forwarding audio input decibels for UI visualizer waves.
  void Function(double soundLevel)? _soundLevelCallback;

  /// Cached callback for forwarding speech errors.
  void Function(String error)? _errorCallback;

  @override
  bool get isListening {
    // Both the native engine's listening state and our logical user-session flag
    // are checked. This prevents UI flicker during brief internal reconnect cycles
    // when continuous dictation mode restarts after a silent pause.
    return _speechToText.isListening || _userWantsListening;
  }

  @override
  bool get isAvailable {
    // Engine is considered available only when internal initialization succeeded
    // AND the native OS recognition service reports itself as ready.
    return _isInitialized && _speechToText.isAvailable;
  }

  @override
  Future<bool> checkAndRequestPermissions() async {
    try {
      // 1. Check and request Microphone permission (RECORD_AUDIO on Android, NSMicrophone on iOS).
      // Microphone access is essential for capturing raw audio input.
      final micStatus = await Permission.microphone.status;
      if (!micStatus.isGranted) {
        final requestStatus = await Permission.microphone.request();
        if (!requestStatus.isGranted) {
          debugPrint(
            '[SystemSpeechService] Microphone permission denied by user: $requestStatus',
          );
          return false;
        }
      }

      // 2. Check and request Speech Recognition permission (NSSpeechRecognition on iOS).
      // On Android, speech recognition shares the microphone permission, but permission_handler
      // cleanly handles both platforms without side-effects.
      final speechStatus = await Permission.speech.status;
      if (!speechStatus.isGranted) {
        final requestStatus = await Permission.speech.request();
        if (!requestStatus.isGranted) {
          debugPrint(
            '[SystemSpeechService] Speech recognition permission denied by user: $requestStatus',
          );
          return false;
        }
      }

      // All necessary audio and recognition permissions have been granted.
      return true;
    } catch (e) {
      // Catch any unexpected platform channel or permission errors.
      debugPrint(
        '[SystemSpeechService] Exception while requesting permissions: $e',
      );
      return false;
    }
  }

  @override
  Future<bool> initialize({
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  }) async {
    // If the engine has already been initialized and is ready to accept commands,
    // avoid redundant initialization overhead.
    if (_isInitialized && _speechToText.isAvailable) {
      return true;
    }

    try {
      // Initialize the underlying native engine with event callbacks.
      _isInitialized = await _speechToText.initialize(
        onError: (val) {
          debugPrint(
            '[SystemSpeechService] Native error received: ${val.errorMsg} (permanent: ${val.permanent})',
          );

          // If the user still intends to listen and the error is transient/non-permanent
          // (such as a timeout or no speech detected during pause), attempt auto-reconnect.
          if (_userWantsListening && !val.permanent) {
            _cancelReconnectTimer();
            _reconnectTimer = Timer(const Duration(milliseconds: 300), () {
              if (_userWantsListening && !_speechToText.isListening) {
                _startListeningInternal();
              }
            });
          } else {
            // For fatal or permanent errors, notify caller callback directly.
            onError?.call(val.errorMsg);
          }
        },
        onStatus: (status) {
          debugPrint('[SystemSpeechService] Native status changed: $status');

          // Native speech recognition engines on iOS/Android often stop automatically
          // after a short period of silence (e.g. 'done' or 'notListening').
          // If the user is still in listening mode, save current transcript and restart.
          if ((status == 'done' || status == 'notListening') &&
              _userWantsListening) {
            if (_currentSessionText.isNotEmpty) {
              _accumulatedText = _combineText(
                _accumulatedText,
                _currentSessionText,
              );
              _currentSessionText = '';
            }

            _cancelReconnectTimer();
            _reconnectTimer = Timer(const Duration(milliseconds: 250), () {
              if (_userWantsListening && !_speechToText.isListening) {
                _startListeningInternal();
              }
            });
          }

          // Forward status string to external listener if provided.
          onStatus?.call(status);
        },
      );

      return _isInitialized;
    } catch (e) {
      // Capture and log any native initialization exception.
      debugPrint('[SystemSpeechService] Initialization exception caught: $e');
      _isInitialized = false;
      return false;
    }
  }

  @override
  Future<void> startListening({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    void Function(double soundLevel)? onSoundLevelChange,
    void Function(String error)? onError,
    void Function(String status)? onStatus,
  }) async {
    // Step 1: Verify and request OS-level permissions before accessing audio hardware.
    final hasPermission = await checkAndRequestPermissions();
    if (!hasPermission) {
      onError?.call(
        'Microphone and speech recognition permissions are required to proceed.',
      );
      return;
    }

    // Step 2: Ensure the speech recognition engine is initialized.
    if (!_isInitialized || !_speechToText.isAvailable) {
      final initialized = await initialize(
        onError: onError,
        onStatus: onStatus,
      );
      if (!initialized) {
        onError?.call('Failed to initialize speech recognition engine.');
        return;
      }
    }

    // Step 3: Reset state and buffers for the new recording session.
    _cancelReconnectTimer();
    _userWantsListening = true;
    _accumulatedText = '';
    _currentSessionText = '';
    _currentLocaleId = localeId;
    _resultCallback = onResult;
    _soundLevelCallback = onSoundLevelChange;
    _errorCallback = onError;

    // Step 4: Trigger the native recognition listener.
    await _startListeningInternal();
  }

  /// Internal method to trigger the native platform listening session with dictation options.
  Future<void> _startListeningInternal() async {
    // Guard against race conditions where the user cancelled or stopped listening
    // while a reconnect timer was pending in the event loop.
    if (!_userWantsListening) return;

    try {
      await _speechToText.listen(
        listenOptions: stt.SpeechListenOptions(
          localeId: _currentLocaleId,
          listenMode:
              stt.ListenMode.dictation, // Continuous dictation for sentences
          partialResults: true, // Receive streaming interim words
          pauseFor: const Duration(
            seconds: 10,
          ), // Maximum pause allowed before pausing
          listenFor: const Duration(minutes: 10), // Maximum session length
        ),
        onSoundLevelChange: _soundLevelCallback,
        onResult: (result) {
          // Update current session's recognized words.
          _currentSessionText = result.recognizedWords.trim();

          // Concatenate accumulated previous fragments with current partial words.
          final fullText = _combineText(_accumulatedText, _currentSessionText);

          // Emit current combined transcript to the UI stream as intermediate result.
          _resultCallback?.call(fullText, false);

          // When the native engine marks the current phrase as final, commit it
          // into the accumulated buffer and reset current session text.
          if (result.finalResult) {
            _accumulatedText = fullText;
            _currentSessionText = '';
          }
        },
      );
    } catch (e) {
      // Log failure and notify caller through error callback.
      debugPrint('[SystemSpeechService] _startListeningInternal exception: $e');
      _errorCallback?.call('Error starting speech recognition: $e');
    }
  }

  /// Concatenates two text fragments cleanly with a separating space.
  String _combineText(String prefix, String suffix) {
    // Return the non-empty fragment if either is empty to avoid leading/trailing spaces.
    if (prefix.isEmpty) return suffix;
    if (suffix.isEmpty) return prefix;
    return '$prefix $suffix';
  }

  /// Cancels and clears the pending reconnect timer to avoid memory leaks.
  void _cancelReconnectTimer() {
    // Invalidate active timer handle.
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  @override
  Future<String> stopListening() async {
    // 1. Mark user intent as stopped so auto-reconnect logic will not trigger.
    _userWantsListening = false;
    _cancelReconnectTimer();

    // 2. Stop the native engine gracefully so it finishes processing pending audio frames.
    try {
      if (_speechToText.isListening) {
        await _speechToText.stop();
      }
    } catch (e) {
      debugPrint('[SystemSpeechService] stopListening exception: $e');
    }

    // 3. Compile the complete transcript from accumulated and final session words.
    final fullText = _combineText(_accumulatedText, _currentSessionText).trim();

    // 4. Reset internal text buffers for future sessions.
    _accumulatedText = '';
    _currentSessionText = '';

    return fullText;
  }

  @override
  Future<void> cancelListening() async {
    // 1. Reset user listening intent and cancel any reconnection timers.
    _userWantsListening = false;
    _cancelReconnectTimer();

    // 2. Immediately discard accumulated transcripts without emitting any final results.
    _accumulatedText = '';
    _currentSessionText = '';

    // 3. Tell the native engine to cancel recognition immediately and drop audio buffers.
    try {
      if (_speechToText.isListening) {
        await _speechToText.cancel();
      }
    } catch (e) {
      debugPrint('[SystemSpeechService] cancelListening exception: $e');
    }
  }

  @override
  String mapLanguageToLocale(TranslationLanguage? language) {
    // If no language is provided, fallback to standard US English.
    if (language == null) {
      return 'en_US';
    }

    // Map known application language codes to their standard BCP-47 locale identifiers
    // supported by Apple Speech and Android SpeechRecognizer engines.
    switch (language.code.toLowerCase()) {
      case 'vi':
        return 'vi_VN';
      case 'en':
        return 'en_US';
      case 'ja':
        return 'ja_JP';
      case 'ko':
        return 'ko_KR';
      case 'zh':
        return 'zh_CN';
      case 'zh-tw':
        return 'zh_TW';
      case 'th':
        return 'th_TH';
      case 'fr':
        return 'fr_FR';
      case 'de':
        return 'de_DE';
      case 'es':
        return 'es_ES';
      case 'it':
        return 'it_IT';
      case 'ru':
        return 'ru_RU';
      case 'pt':
        return 'pt_BR';
      case 'id':
        return 'id_ID';
      case 'ms':
        return 'ms_MY';
      case 'tl':
      case 'fil':
        return 'fil_PH';
      case 'hi':
        return 'hi_IN';
      case 'ar':
        return 'ar_SA';
      case 'tr':
        return 'tr_TR';
      case 'nl':
        return 'nl_NL';
      case 'pl':
        return 'pl_PL';
      default:
        // Default pattern for unlisted languages: lowercase code with uppercase region.
        return '${language.code}_${language.code.toUpperCase()}';
    }
  }

  @override
  void dispose() {
    // Cancel any background reconnect timer to prevent timer leaks.
    _cancelReconnectTimer();

    // Abort any ongoing native speech session.
    cancelListening();
  }
}
