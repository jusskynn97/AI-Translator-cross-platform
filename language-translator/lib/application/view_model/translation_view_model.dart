import 'dart:async';

import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/history_repository.dart';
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
  final TranslationRepository _translationRepository;
  final HistoryRepository _historyRepository;
  final TtsService _ttsService;
  final SettingsRepository _settingsRepository;
  final ConnectivityService _connectivityService;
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

    if (savedSource == null && savedTarget == null) return;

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
    final newTarget = currentSource ?? .english;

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
    if (state.isSpeaking(languageType)) {
      await _ttsService.stop();
      emit(state.copyWith(speakingLanguageType: const Nullable(null)));
      return;
    }

    final trimmedText = text?.trim() ?? '';
    if (trimmedText.isEmpty) return;

    final isSource = languageType == .source;
    final language = isSource
        ? state.sourceLanguage ?? state.targetLanguage
        : state.targetLanguage;

    emit(state.copyWith(speakingLanguageType: Nullable(languageType)));
    try {
      await _ttsService.speak(trimmedText, language: language);
    } finally {
      emit(state.copyWith(speakingLanguageType: const Nullable(null)));
    }
  }

  /// Stop any TTS playback currently in progress.
  Future<void> stopSpeaking() async {
    if (state.speakingLanguageType == null) return;
    await _ttsService.stop();
    emit(state.copyWith(speakingLanguageType: const Nullable(null)));
  }

  /// Called when input text changes in UI (with debounce)
  void onInputTextChanged(String text) {
    emit(state.copyWith(inputText: text));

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
  }) async {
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
      ),
    );

    final srcLang = sourceLanguage ?? state.sourceLanguage?.code ?? 'auto';
    final tgtLang = targetLanguage ?? state.targetLanguage.code;

    await handleCallData(
      apiCall: _translationRepository.translateText(
        text: normalizedText,
        sourceLanguage: srcLang,
        targetLanguage: tgtLang,
      ),
      showLoading: false,
      onSuccess: (response) {
        emit(
          state.copyWith(
            status: .success,
            actionStatus: .success,
            errorMessage: const Nullable(null),
            targetText: response.translatedText,
            translationResult: Nullable(response),
          ),
        );
        _saveToHistory(
          sourceLanguage: state.sourceLanguage?.displayName ?? 'Auto-Detect',
          targetLanguage: state.targetLanguage.displayName,
          sourceText: normalizedText,
          targetText: response.translatedText,
        );
      },
      onError: (error, errorMessage, errorDetail) {
        emit(
          state.copyWith(
            status: .failure,
            actionStatus: .failure,
            errorMessage: Nullable(errorMessage),
          ),
        );
      },
    );
  }

  Future<void> _saveToHistory({
    required String sourceLanguage,
    required String targetLanguage,
    required String sourceText,
    required String targetText,
  }) async {
    if (sourceText.trim().isEmpty || targetText.trim().isEmpty) return;
    try {
      final item = HistoryItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        sourceText: sourceText.trim(),
        targetText: targetText.trim(),
        createdAt: DateTime.now(),
      );
      await _historyRepository.saveHistoryItem(item);
    } catch (_) {}
  }

  /// Sets action status to editing
  void editInputText() {
    emit(state.copyWith(actionStatus: .editing));
  }

  /// Clears input and target texts and resets translation state
  void clearInputText() {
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
