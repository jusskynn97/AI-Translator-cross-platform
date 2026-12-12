import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

class OfflineSpeechModel {
  OfflineSpeechModel._();

  static final instance = OfflineSpeechModel._();
  static const _baseUrl =
      'https://huggingface.co/csukuangfj/sherpa-onnx-whisper-base/resolve/bb53ee204431c90d314c1cc08d28d23e5b7927cc';
  static const _files = [
    (
      'base-encoder.int8.onnx',
      29120534,
      '0b8fb1304b6109976038efff5ace81720e00386f3ff6b54ee8c75291ca0a1e11',
    ),
    (
      'base-decoder.int8.onnx',
      130672026,
      '9759d217388a01b3a4c7c15533201067b48ae819c4daafc8624e64b9409dc02d',
    ),
    (
      'base-tokens.txt',
      816730,
      'b34b360dbb493e781e479794586d661700670d65564001f23024971d1f2fa126',
    ),
  ];
  static const totalBytes = 160609290;

  final _progress = ValueNotifier<double?>(null);
  ValueListenable<double?> get progress => _progress;
  CancelToken? _download;
  bool _decoding = false;
  bool _deleting = false;

  Future<Directory> _directory() async => Directory(
    '${(await getApplicationSupportDirectory()).path}/offline-speech-base-v1',
  );

  Future<bool> isInstalled() async {
    final dir = await _directory();
    for (final (name, bytes, _) in _files) {
      final file = File('${dir.path}/$name');
      if (!await file.exists() || await file.length() != bytes) return false;
    }
    return true;
  }

  Future<void> download() async {
    if (_download != null || _deleting) return;
    final token = _download = CancelToken();
    _progress.value = 0;
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 25),
      ),
    );
    Directory? staging;
    try {
      if (await isInstalled()) return;
      final dir = await _directory();
      staging = await dir.parent.createTemp('speech-model-');
      var completed = 0;
      for (final (name, bytes, checksum) in _files) {
        final path = '${staging.path}/$name';
        await dio.download(
          '$_baseUrl/$name',
          path,
          cancelToken: token,
          onReceiveProgress: (received, _) {
            if (received > bytes) token.cancel('Unexpected speech model size');
            _progress.value =
                (completed + received.clamp(0, bytes)) / totalBytes;
          },
        );
        final file = File(path);
        if (await file.length() != bytes ||
            (await sha256.bind(file.openRead()).first).toString() != checksum) {
          throw const FormatException(
            'Downloaded speech model failed verification.',
          );
        }
        completed += bytes;
      }
      if (token.isCancelled) return;
      if (await dir.exists()) await dir.delete(recursive: true);
      await staging.rename(dir.path);
    } finally {
      dio.close(force: true);
      if (staging != null && await staging.exists()) {
        await staging.delete(recursive: true);
      }
      _download = null;
      _progress.value = null;
    }
  }

  void cancelDownload() => _download?.cancel();

  Future<void> remove() async {
    if (_decoding || _download != null || _deleting) {
      throw StateError('Wait for the current speech task to finish.');
    }
    _deleting = true;
    try {
      final dir = await _directory();
      if (await dir.exists()) await dir.delete(recursive: true);
    } finally {
      _deleting = false;
    }
  }

  Future<({String text, String? language})> transcribe(
    String wav,
    String? language,
  ) async {
    if (_decoding || _deleting) {
      throw StateError('The offline speech model is busy.');
    }
    _decoding = true;
    try {
      if (!await isInstalled()) {
        throw StateError(
          'Download the offline speech model in Settings → Manage offline packs.',
        );
      }
      final path = (await _directory()).path;
      return await Isolate.run(() => _decode(path, wav, language));
    } finally {
      _decoding = false;
    }
  }
}

({String text, String? language}) _decode(
  String path,
  String wav,
  String? language,
) {
  sherpa.initBindings();
  final wave = sherpa.readWave(wav);
  final speech = _prepareRecording(wave.samples, wave.sampleRate);
  if (speech.isEmpty) return (text: '', language: language);
  final code = switch (language) {
    'fil' => 'tl',
    'zh-TW' => 'zh',
    final language => language ?? '',
  };
  // Languages supported by the pinned multilingual Whisper Base model.
  const supported =
      'af am ar as az ba be bg bn bo br bs ca cs cy da de el en '
      'es et eu fa fi fo fr gl gu ha haw he hi hr ht hu hy id is it ja jw ka kk '
      'km kn ko la lb ln lo lt lv mg mi mk ml mn mr ms mt my ne nl nn no oc pa '
      'pl ps pt ro ru sa sd si sk sl sn so sq sr su sv sw ta te tg th tk tl tr '
      'tt uk ur uz vi yi yo zh';
  if (code.isNotEmpty && !supported.split(' ').contains(code)) {
    throw StateError('The selected speech language is unavailable offline.');
  }
  final recognizer = sherpa.OfflineRecognizer(
    sherpa.OfflineRecognizerConfig(
      model: sherpa.OfflineModelConfig(
        whisper: sherpa.OfflineWhisperModelConfig(
          encoder: '$path/base-encoder.int8.onnx',
          decoder: '$path/base-decoder.int8.onnx',
          language: code,
          task: 'transcribe',
        ),
        tokens: '$path/base-tokens.txt',
        modelType: 'whisper',
        numThreads: 2,
        debug: false,
      ),
    ),
  );
  try {
    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(samples: speech, sampleRate: wave.sampleRate);
      recognizer.decode(stream);
      final result = recognizer.getResult(stream);
      final detected = result.lang.replaceAll(RegExp(r'[<|>]'), '').trim();
      return (
        text: _cleanTranscript(result.text),
        language: language ?? (detected.isEmpty ? null : detected),
      );
    } finally {
      stream.free();
    }
  } finally {
    recognizer.free();
  }
}

// Trim room noise before and after the utterance. Quiet speech is amplified
// before inference, while pauses and syllable timing inside it are preserved.
Float32List _prepareRecording(Float32List samples, int rate) {
  if (samples.isEmpty || rate <= 0) return Float32List(0);
  final frame = rate ~/ 50;
  final levels = <double>[];
  var loudest = 0.0;
  for (var offset = 0; offset < samples.length; offset += frame) {
    final end = math.min(offset + frame, samples.length);
    var energy = 0.0;
    for (var i = offset; i < end; i++) {
      energy += samples[i] * samples[i];
    }
    final level = math.sqrt(energy / (end - offset));
    levels.add(level);
    loudest = math.max(loudest, level);
  }
  final threshold = math.max(0.002, loudest * 0.13);
  final first = levels.indexWhere((level) => level >= threshold);
  final last = levels.lastIndexWhere((level) => level >= threshold);
  if (first < 0 || last - first < 5) return Float32List(0);
  final start = math.max(0, (first - 8) * frame);
  final end = math.min(samples.length, (last + 10) * frame);
  final clip = Float32List.sublistView(samples, start, end);
  var peak = 0.0;
  for (final sample in clip) {
    peak = math.max(peak, sample.abs());
  }
  final gain = math.min(10.0, 0.85 / peak);
  for (var i = 0; i < clip.length; i++) {
    clip[i] *= gain;
  }
  return clip;
}

String _cleanTranscript(String raw) {
  final text = raw.trim();
  final words = RegExp(
    r'[\p{L}\p{N}]+',
    unicode: true,
  ).allMatches(text.toLowerCase()).map((word) => word[0]!).toList();
  if (words.length >= 5 && words.every((word) => word == words.first)) {
    return '';
  }
  return text;
}
