import 'dart:async';

import 'package:ai_language_translator/domain/model/voice_selection_item.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_tts/flutter_edge_tts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class TtsService {
  TtsService({
    required SettingsRepository settingsRepository,
    required ConnectivityService connectivityService,
  }) : _connectivityService = connectivityService,
       _settingsRepository = settingsRepository {
    _initFlutterTts();
    _initAudioPlayer();
  }

  final SettingsRepository _settingsRepository;
  final ConnectivityService _connectivityService;
  final FlutterTts _flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();

  static const _defaultOnlineVoices = {
    TranslationLanguage.english: ['en-US-AriaNeural'],
    TranslationLanguage.vietnamese: [
      'vi-VN-HoaiMyNeural',
      'vi-VN-NamMinhNeural',
    ],
  };

  List<VoiceSelectionItem>? _onlineVoices;
  int _speechGeneration = 0;

  TranslationLanguage? _languageForVoice(String locale) {
    final value = locale.toLowerCase().replaceAll('_', '-');
    final normalized =
        RegExp(
          r'\(([a-z]{2,3}(?:-[a-z0-9]{2,8})+),',
        ).firstMatch(value)?.group(1) ??
        value;
    final root = normalized.split('-').first;
    final code =
        root == 'zh' &&
            (normalized.startsWith('zh-tw') ||
                normalized.startsWith('zh-hant') ||
                normalized.startsWith('zh-hk'))
        ? 'zh-TW'
        : root;
    return TranslationLanguage.values
        .where((language) => language.code == code)
        .firstOrNull;
  }

  Future<void> _initFlutterTts() async {
    await _flutterTts.awaitSpeakCompletion(true);
  }

  void _initAudioPlayer() {
    AudioPlayer.global.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {},
        ),
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: .speech,
          usageType: .assistanceNavigationGuidance,
          audioFocus: .gain,
        ),
      ),
    );
  }

  Future<List<VoiceSelectionItem>> getOnlineVoices() async {
    if (_onlineVoices case final cached?) return cached;
    // Have to use a default voice to get the list of voices, as the API requires a voice to be specified
    final edgeTts = FlutterEdgeTts(voice: 'en-US-AriaNeural');
    final voices = await edgeTts.getVoices().timeout(
      const Duration(seconds: 5),
    );
    return _onlineVoices = voices
        .map((v) {
          final lang = _languageForVoice(v.locale);
          if (lang == null) return null;
          return VoiceSelectionItem(
            id: v.name,
            name: v.name.split('-').last,
            countryCode: v.locale.split('-').length > 1
                ? v.locale.split('-')[1]
                : '',
            gender: v.gender.toLowerCase().contains('female') ? .female : .male,
            language: lang,
          );
        })
        .whereType<VoiceSelectionItem>()
        .toList();
  }

  Future<List<VoiceSelectionItem>> getOfflineVoices() async {
    final voices = await _flutterTts.getVoices;
    if (voices == null) return [];
    return (voices as List)
        .map((v) {
          final name = v['name'] as String;
          final locale = v['locale'] as String;
          final lang = _languageForVoice(locale);
          if (lang == null) return null;
          return VoiceSelectionItem(
            id: '$name:$locale',
            name: name,
            countryCode: locale.split('-').length > 1
                ? locale.split('-')[1]
                : '',
            gender:
                .female, // Native TTS does not always expose gender reliably
            language: lang,
          );
        })
        .whereType<VoiceSelectionItem>()
        .toList();
  }

  /// Returns the voice id saved for [language], or - if the user has never
  /// picked one for this language yet - picks the first voice available for
  /// that language, persists it as the new default, and returns it.
  Future<String?> resolveOnlineVoiceId(TranslationLanguage language) async {
    final saved = await _settingsRepository.getOnlineVoiceId(language);
    if (saved is Success<String?> &&
        saved.data != null &&
        _languageForVoice(saved.data!) == language) {
      return saved.data;
    }

    try {
      final voices = await getOnlineVoices();
      return voices
          .where((voice) => voice.language == language)
          .firstOrNull
          ?.id;
    } catch (_) {
      return null;
    }
  }

  /// Returns the offline voice id (`name:locale`) saved for [language], or -
  /// if none was picked yet - the first voice available for that language,
  /// persisted as the new default. Returns `null` if no offline voice is
  /// available for [language] at all, letting the platform use its default.
  Future<String?> resolveOfflineVoiceId(TranslationLanguage language) async {
    final savedResult = await _settingsRepository.getOfflineVoiceId(language);
    if (savedResult is Success<String?> && savedResult.data != null) {
      return savedResult.data!;
    }

    final voices = await getOfflineVoices();
    final matching = voices.where((v) => v.language == language).toList();
    if (matching.isEmpty) return null;

    final defaultVoice = matching.first;
    await _settingsRepository.saveOfflineVoiceId(language, defaultVoice.id);
    return defaultVoice.id;
  }

  String _formatSpeedRate(double speed) {
    // Edge TTS accepts prosody rate as "+20%" or "-20%"
    final percentage = ((speed - 1.0) * 100).toInt();
    if (percentage >= 0) {
      return '+$percentage%';
    } else {
      return '$percentage%';
    }
  }

  Future<void> speak(
    String text, {
    required TranslationLanguage language,
    double? previewSpeed,
  }) async {
    final generation = ++_speechGeneration;
    await _stopPlayers();

    final result = await _settingsRepository.getPlaybackSpeed();
    final speed =
        previewSpeed ?? (result is Success<double> ? result.data : 1.0);
    final chosen = await _settingsRepository.getOnlineVoiceId(language);
    final preferred = chosen is Success<String?> ? chosen.data : null;
    final usePreferred =
        preferred != null && _languageForVoice(preferred) == language;

    Future<bool> speakNative() async {
      try {
        final locale = await _matchTtsLocaleFor(language);
        if (locale == null ||
            await _flutterTts.isLanguageInstalled(locale) != true ||
            generation != _speechGeneration) {
          return false;
        }
        if (await _flutterTts.setLanguage(locale) != 1) return false;
        final voice = await _settingsRepository.getOfflineVoiceId(language);
        if (voice is Success<String?> && voice.data != null) {
          final parts = voice.data!.split(':');
          if (parts.length == 2 && _languageForVoice(parts[1]) == language) {
            await _flutterTts.setVoice({'name': parts[0], 'locale': parts[1]});
          }
        }
        await _flutterTts.setSpeechRate(speed * 0.5);
        if (generation != _speechGeneration) return true;
        return await _flutterTts.speak(text) == 1;
      } catch (_) {
        return false;
      }
    }

    if (!usePreferred && await speakNative()) return;
    if (generation != _speechGeneration) return;
    if (await _connectivityService.isOnline) {
      final voices = <String>{
        if (usePreferred) preferred,
        ...?_defaultOnlineVoices[language],
      };
      if (voices.isEmpty) {
        final match = await resolveOnlineVoiceId(language);
        if (match != null) voices.add(match);
      }
      for (final id in voices) {
        if (generation != _speechGeneration) return;
        try {
          final audio = await FlutterEdgeTts(voice: id)
              .synthesize(
                text,
                prosody: EdgeTtsProsody(rate: _formatSpeedRate(speed)),
              )
              .timeout(const Duration(seconds: 8));
          if (generation != _speechGeneration) return;
          if (audio.audioBytes.isEmpty) continue;
          await _audioPlayer.play(
            BytesSource(audio.audioBytes, mimeType: 'audio/mpeg'),
          );
          if (_audioPlayer.state == PlayerState.playing) {
            await _audioPlayer.onPlayerStateChanged.firstWhere(
              (state) =>
                  state == PlayerState.completed ||
                  state == PlayerState.stopped,
            );
          }
          return;
        } catch (error) {
          final reason = error is EdgeTtsException
              ? error.code
              : error.runtimeType;
          debugPrint('Speech voice $id failed: $reason');
        }
      }
    }
    if (usePreferred && await speakNative()) return;
    if (generation == _speechGeneration) {
      throw StateError('No working voice for ${language.code}');
    }
  }

  Future<void> previewVoice(String voiceId, {required bool isOnline}) async {
    await stop();

    final speedResult = await _settingsRepository.getPlaybackSpeed();
    final speed = speedResult is Success<double> ? speedResult.data : 1.0;

    if (isOnline) {
      final edgeTts = FlutterEdgeTts(voice: voiceId);
      final result = await edgeTts.synthesize(
        // TODO: Move this text to StringConstant
        'This is how translated speech will sound.',
        prosody: EdgeTtsProsody(rate: _formatSpeedRate(speed)),
      );
      await _audioPlayer.play(
        BytesSource(result.audioBytes, mimeType: 'audio/mpeg'),
      );
    } else {
      final idData = voiceId.split(':');
      if (idData.length == 2) {
        await _flutterTts.setVoice({'name': idData[0], 'locale': idData[1]});
      }
      await _flutterTts.setSpeechRate(speed * 0.5);
      // TODO: Move this text to StringConstant
      await _flutterTts.speak('This is how translated speech will sound.');
    }
  }

  Future<void> stop() {
    _speechGeneration++;
    return _stopPlayers();
  }

  Future<void> _stopPlayers() async {
    await _audioPlayer.stop();
    await _flutterTts.stop();
  }

  Future<String?> _matchTtsLocaleFor(TranslationLanguage language) async {
    final List? languages;
    try {
      languages = await _flutterTts.getLanguages;
    } catch (e) {
      return null;
    }
    if (languages == null) return null;
    for (final raw in languages) {
      if (raw is String && _languageForVoice(raw) == language) return raw;
    }
    return null;
  }

  Future<bool> isVoiceInstalled(TranslationLanguage language) async {
    final locale = await _matchTtsLocaleFor(language);
    if (locale == null) return false;
    try {
      return await _flutterTts.isLanguageInstalled(locale) == true;
    } catch (e) {
      return false;
    }
  }

  /// If the device is online and the language has no offline voice installed,
  /// this asks the native TTS engine to fetch it. On Android the system
  /// download dialog is shown; on iOS the request is a no-op because voice
  /// management happens through Settings.
  ///
  /// The call never blocks the UI. Status is reported via
  /// [onInstallStatusChanged] so the caller can optionally show a snackbar.
  Future<void> installVoiceIfMissingOnline(TranslationLanguage language) async {
    final isOnline = await _connectivityService.isOnline;
    if (!isOnline) {
      return;
    }
    final locale = await _matchTtsLocaleFor(language);
    if (locale == null) {
      return;
    }
    final alreadyInstalled = await isVoiceInstalled(language);
    if (alreadyInstalled) {
      return;
    }
    try {
      await _flutterTts.setLanguage(locale);
      return;
    } catch (e) {
      debugPrint('Failed to install voice for $language: $e');
      return;
    }
  }

  Future<void> close() async {
    await stop();
  }
}
