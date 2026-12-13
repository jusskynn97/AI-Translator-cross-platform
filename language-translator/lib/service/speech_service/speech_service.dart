import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ai_language_translator/service/speech_service/offline_speech_model.dart';

enum SpeechPhase { preparing, recording, processing }

typedef SpeechTranscript = ({String text, String? language, bool offline});

class _SpeechTurn {
  final stop = Completer<void>();
  final request = CancelToken();
  bool cancelled = false;

  void finish() {
    if (!stop.isCompleted) stop.complete();
  }

  void cancel() {
    cancelled = true;
    finish();
    request.cancel();
  }
}

@lazySingleton
class SpeechService {
  SpeechService(this._connectivity, this._tts, @Named('appDio') this._dio);

  final ConnectivityService _connectivity;
  final TtsService _tts;
  final Dio _dio;
  final _offlineSpeech = OfflineSpeechModel.instance;

  _SpeechTurn? _turn;
  static const _recordingLimit = Duration(seconds: 22);
  static const _setupLimit = Duration(seconds: 5);

  Future<SpeechTranscript?> capture({
    TranslationLanguage? language,
    bool stopAfterSilence = false,
    void Function(SpeechPhase)? onPhase,
    void Function(double)? onSoundLevel,
  }) async {
    if (_turn != null) throw StateError('The microphone is already in use.');
    final turn = _turn = _SpeechTurn();
    onPhase?.call(.preparing);
    try {
      final permission = await Permission.microphone.request();
      if (turn.stop.isCompleted) return null;
      if (!permission.isGranted) {
        throw StateError(
          permission.isPermanentlyDenied
              ? 'Allow microphone access in Android app settings.'
              : 'Allow microphone access to record speech.',
        );
      }

      await _tts.stop().timeout(const Duration(seconds: 1), onTimeout: () {});
      final links = await Connectivity().checkConnectivity();
      final useServer =
          NetworkConfiguration.apiUrl.isNotEmpty &&
          links.any((link) => link != ConnectivityResult.none) &&
          await _connectivity.isOnline.timeout(
            const Duration(milliseconds: 900),
            onTimeout: () => true,
          );
      if (turn.stop.isCompleted) return null;
      if (!useServer && !await _offlineSpeech.isInstalled()) {
        throw StateError(
          'Download the offline speech model in Settings → Manage offline packs.',
        );
      }
      return await _recordAndTranscribe(
        turn,
        language,
        useServer,
        stopAfterSilence,
        onPhase,
        onSoundLevel,
      );
    } on DioException catch (error) {
      if (turn.cancelled) return null;
      final body = error.response?.data;
      final failure = body is Map ? body['error'] : null;
      final message = failure is Map ? failure['message'] : null;
      throw StateError(
        message is String ? message : 'Cannot reach online speech recognition.',
      );
    } on TimeoutException {
      if (turn.cancelled) return null;
      throw StateError(
        'The microphone or speech service did not respond. Try again.',
      );
    } finally {
      if (identical(_turn, turn)) _turn = null;
    }
  }

  Future<SpeechTranscript?> _recordAndTranscribe(
    _SpeechTurn turn,
    TranslationLanguage? language,
    bool useServer,
    bool stopAfterSilence,
    void Function(SpeechPhase)? onPhase,
    void Function(double)? onSoundLevel,
  ) async {
    final dir = await (await getTemporaryDirectory()).createTemp('speech_');
    final recorder = AudioRecorder();
    StreamSubscription<Amplitude>? levels;
    var recording = false;
    try {
      if (turn.stop.isCompleted) return null;
      final path = '${dir.path}/turn.wav';
      await recorder
          .start(
            const RecordConfig(
              encoder: AudioEncoder.wav,
              sampleRate: 16000,
              numChannels: 1,
            ),
            path: path,
          )
          .timeout(_setupLimit);
      recording = true;
      if (!turn.stop.isCompleted) {
        onPhase?.call(.recording);
        final clock = Stopwatch()..start();
        Duration? lastSpeech;
        var speechFrames = 0;
        levels = recorder
            .onAmplitudeChanged(const Duration(milliseconds: 120))
            .listen((sample) {
              if (turn.stop.isCompleted) return;
              onSoundLevel?.call((sample.current + 55).clamp(0, 45).toDouble());
              if (!stopAfterSilence) return;
              if (sample.current > -42) {
                speechFrames++;
                lastSpeech = clock.elapsed;
              } else if (speechFrames >= 3 &&
                  lastSpeech != null &&
                  clock.elapsed - lastSpeech! >=
                      const Duration(milliseconds: 1500)) {
                turn.finish();
              }
            }, onError: (Object _) {});
        await turn.stop.future.timeout(_recordingLimit, onTimeout: turn.finish);
      }
      await levels?.cancel();
      levels = null;
      if (turn.cancelled) return null;
      onPhase?.call(.processing);
      final savedPath = await recorder.stop().timeout(
        const Duration(seconds: 3),
      );
      recording = false;
      if (turn.cancelled || savedPath == null) return null;
      final file = File(savedPath);
      if (await file.length() < 3200) {
        return (text: '', language: language?.code, offline: !useServer);
      }
      if (useServer) {
        try {
          final response = await _dio.post<Map<String, dynamic>>(
            '/speech/transcriptions/',
            data: {
              'audio': base64Encode(await file.readAsBytes()),
              if (language != null) 'language': language.code,
            },
            cancelToken: turn.request,
            options: Options(
              receiveTimeout: const Duration(seconds: 22),
              extra: {
                NetworkConstant.skipEnvelope: true,
                NetworkConstant.retryCount: NetworkConstant.maxRetryCount,
              },
            ),
          );
          return turn.cancelled
              ? null
              : (
                  text: (response.data!['text'] as String).trim(),
                  language: response.data!['language'] as String?,
                  offline: false,
                );
        } on DioException catch (error) {
          if (turn.cancelled) return null;
          final unavailable = {
            DioExceptionType.connectionError,
            DioExceptionType.connectionTimeout,
            DioExceptionType.receiveTimeout,
            DioExceptionType.sendTimeout,
          }.contains(error.type);
          if (!unavailable || !await _offlineSpeech.isInstalled()) rethrow;
        }
      }
      if (turn.cancelled) return null;
      final result = await _offlineSpeech.transcribe(savedPath, language?.code);
      return turn.cancelled
          ? null
          : (text: result.text, language: result.language, offline: true);
    } finally {
      await levels?.cancel();
      if (recording) {
        try {
          await recorder.cancel().timeout(const Duration(seconds: 2));
        } catch (_) {}
      }
      try {
        await recorder.dispose().timeout(const Duration(seconds: 2));
      } catch (_) {}
      if (await dir.exists()) await dir.delete(recursive: true);
    }
  }

  void finish() => _turn?.finish();

  void cancel() => _turn?.cancel();
}
