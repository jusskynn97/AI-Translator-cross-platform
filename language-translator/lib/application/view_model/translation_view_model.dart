import 'dart:async';

import 'package:ai_language_translator/domain/repository/history_repository.dart';

import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/tts_service/tts_service.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/debouncer.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

part 'translation_state.dart';

@lazySingleton
class TranslationViewModel extends BaseCubit<TranslationState> {
  TranslationViewModel(
    this._translationRepository,
    this._settingsRepository,
    this._historyRepository,
    this._ttsService,
    this._connectivityService,
  ) : super(const TranslationState()) {
    _restoreSavedLanguages();
  }
  final HistoryRepository _historyRepository;
  final TranslationRepository _translationRepository;
  final TtsService _ttsService;
  final SettingsRepository _settingsRepository;
  final ConnectivityService _connectivityService;
  int _translationRevision = 0;
  int _speechRevision = 0;
  final Debouncer _debouncer = Debouncer(duration: const Duration(seconds: 1));

  /// Restore the last-used source/target language pair from local storage
  /// (via [SettingsRepository]) so the app opens with the same pair the user
  /// left off with.
  Future<void> _restoreSavedLanguages() async {
    final sourceResult = await _settingsRepository.getSourceLanguage();
    final targetResult = await _settingsRepository.getTargetLanguage();

    final savedSource = sourceResult is Success<TranslationLanguage?>
        ? sourceResult.data
        : null;
    final savedTarget = targetResult is Success<TranslationLanguage?>
        ? targetResult.data
        : null;

    if (isClosed || (savedSource == null && savedTarget == null)) return;

    emit(
      state.copyWith(
        sourceLanguage: savedSource,
        targetLanguage: savedTarget ?? state.targetLanguage,
      ),
    );
  }

  /// Kicks off an unawaited background check for the given language: if the
  /// app is online and the native TTS engine does not yet have an offline
  /// voice pack for [language], the system install flow is started.
  void _ensureOfflineVoiceInstalled(TranslationLanguage? language) {
    if (language == null) return;
    Future<void> run() async {
      final online = await _connectivityService.isOnline;
      if (!online) return;
      await _ttsService.installVoiceIfMissingOnline(language);
    }

    unawaited(run());
  }

  /// Set source language for translation. Pass `null` for Auto-Detect.
  void setSourceLanguage(TranslationLanguage? language) {
    _settingsRepository.saveSourceLanguage(language);
    if (language == null) {
      emit(state.copyWith(clearSourceLanguage: true));
    } else {
      emit(state.copyWith(sourceLanguage: language));
    }
    _ensureOfflineVoiceInstalled(language);
    if (state.inputText.trim().isNotEmpty) {
      translate(state.inputText.trim());
    }
  }

  void setLanguages(TranslationLanguage? source, TranslationLanguage target) {
    unawaited(_settingsRepository.saveSourceLanguage(source));
    unawaited(_settingsRepository.saveTargetLanguage(target));
    emit(
      state.copyWith(
        sourceLanguage: source,
        clearSourceLanguage: source == null,
        targetLanguage: target,
      ),
    );
    if (state.inputText.trim().isNotEmpty) {
      unawaited(translate(state.inputText));
    }
  }

  /// Set target language for translation.
  void setTargetLanguage(TranslationLanguage language) {
    _settingsRepository.saveTargetLanguage(language);
    emit(state.copyWith(targetLanguage: language));
    _ensureOfflineVoiceInstalled(language);
    if (state.inputText.trim().isNotEmpty) {
      translate(state.inputText.trim());
    }
  }

  /// Swap source and target languages.
  void swapLanguages() {
    final currentSource = state.sourceLanguage;
    final currentTarget = state.targetLanguage;

    final hasTarget = state.targetText.trim().isNotEmpty;
    final newInputText = hasTarget ? state.targetText.trim() : state.inputText;

    final newSource = currentTarget;
    final detectedSource = state.translationResult?.sourceLanguage;
    final newTarget =
        currentSource ?? TranslationLanguage.fromCode(detectedSource);

    _settingsRepository.saveSourceLanguage(newSource);
    _settingsRepository.saveTargetLanguage(newTarget);

    emit(
      state.copyWith(
        sourceLanguage: newSource,
        targetLanguage: newTarget,
        inputText: newInputText,
        targetText: hasTarget ? state.inputText : '',
      ),
    );

    _ensureOfflineVoiceInstalled(newSource);
    _ensureOfflineVoiceInstalled(newTarget);

    if (newInputText.trim().isNotEmpty) {
      translate(newInputText.trim());
    }
  }

  /// Speaks [text] using the voice configured for [languageType], or stops
  /// playback if that panel is already speaking.
  Future<void> toggleSpeak(String? text, LanguageType languageType) async {
    final revision = ++_speechRevision;
    if (state.isSpeaking(languageType)) {
      await _ttsService.stop();
      if (!isClosed && revision == _speechRevision) {
        emit(state.copyWith(speakingLanguageType: const Nullable(null)));
      }
      return;
    }

    final trimmedText = text?.trim() ?? '';
    if (trimmedText.isEmpty) return;

    final detected = state.translationResult?.sourceLanguage;
    final language = languageType == .source
        ? state.sourceLanguage ??
              TranslationLanguage.values
                  .where((item) => item.code == detected)
                  .firstOrNull
        : state.targetLanguage;
    if (language == null) {
      emit(
        state.copyWith(
          status: .failure,
          errorMessage: const Nullable(
            'Choose the input language before playing audio.',
          ),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        speakingLanguageType: Nullable(languageType),
        errorMessage: const Nullable(null),
      ),
    );
    try {
      await _ttsService.speak(trimmedText, language: language);
    } catch (_) {
      if (!isClosed && revision == _speechRevision) {
        emit(
          state.copyWith(
            status: .failure,
            errorMessage: Nullable(
              'No speech voice could play ${language.displayName}.',
            ),
          ),
        );
      }
    } finally {
      if (!isClosed && revision == _speechRevision) {
        emit(state.copyWith(speakingLanguageType: const Nullable(null)));
      }
    }
  }

  /// Called when input text changes in UI (with debounce)
  void onInputTextChanged(String text) {
    _translationRevision++;
    emit(
      state.copyWith(inputText: text, translationResult: const Nullable(null)),
    );

    _debouncer.cancel();
    _debouncer.run(() {
      final normalizedText = text.trim();
      if (normalizedText.isEmpty) {
        emit(
          state.copyWith(
            status: .initial,
            actionStatus: .initial,
            inputText: '',
            targetText: '',
            translationResult: const Nullable(null),
          ),
        );
      } else {
        translate(normalizedText);
      }
    });
  }

  /// Submit input text immediately without debounce
  void submitInputText(String text) {
    _debouncer.cancel();
    translate(text);
  }

  /// Translates text using current active languages or overridden languages
  Future<void> translate(
    String text, {
    String? sourceLanguage,
    String? targetLanguage,
    bool offlineOnly = false,
  }) async {
    _debouncer.cancel();
    final revision = ++_translationRevision;
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      emit(
        state.copyWith(
          status: .initial,
          actionStatus: .initial,
          inputText: '',
          targetText: '',
          translationResult: const Nullable(null),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: .loading,
        actionStatus: .loading,
        errorMessage: const Nullable(null),
        inputText: normalizedText,
        translationResult: const Nullable(null),
      ),
    );

    final srcLang = sourceLanguage ?? state.sourceLanguage?.code ?? 'auto';
    final tgtLang = targetLanguage ?? state.targetLanguage.code;

    await handleCallData(
      apiCall: _translationRepository.translateText(
        text: normalizedText,
        sourceLanguage: srcLang,
        targetLanguage: tgtLang,
        offlineOnly: offlineOnly,
      ),
      showLoading: false,
      onSuccess: (response) {
        if (isClosed || revision != _translationRevision) return;
        emit(
          state.copyWith(
            status: .success,
            actionStatus: .success,
            errorMessage: const Nullable(null),
            targetText: response.translatedText,
            translationResult: Nullable(response),
          ),
        );
        unawaited(
          _historyRepository.recordTranslation(
            source: response.sourceLanguage,
            target: response.targetLanguage,
            original: normalizedText,
            translated: response.translatedText,
            onDevice: response.onDevice,
          ),
        );
      },
      onError: (error, errorMessage, errorDetail) {
        if (isClosed || revision != _translationRevision) return;
        emit(
          state.copyWith(
            status: .failure,
            actionStatus: .failure,
            targetText: '',
            translationResult: const Nullable(null),
            errorMessage: Nullable(
              errorMessage ??
                  error.toString().replaceFirst(
                    RegExp(
                      r'^(Exception: )?(Bad state: |Unsupported operation: )?',
                    ),
                    '',
                  ),
            ),
          ),
        );
      },
    );
  }

  /// Sets action status to editing
  void editInputText() {
    emit(state.copyWith(actionStatus: .editing));
  }

  /// Clears input and target texts and resets translation state
  void clearInputText() {
    _translationRevision++;
    _debouncer.cancel();
    emit(
      state.copyWith(
        status: .initial,
        actionStatus: .initial,
        errorMessage: const Nullable(null),
        inputText: '',
        targetText: '',
        translationResult: const Nullable(null),
      ),
    );
  }

  @override
  Future<void> close() {
    if (state.speakingLanguageType != null) {
      _ttsService.stop();
    }
    _debouncer.cancel();
    return super.close();
  }
}
