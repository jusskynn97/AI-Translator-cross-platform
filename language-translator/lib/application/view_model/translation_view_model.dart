import 'dart:async';

import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/debouncer.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

part 'translation_state.dart';

@lazySingleton
class TranslationViewModel extends BaseCubit<TranslationState> {
  TranslationViewModel(this._translationRepository)
    : super(const TranslationState());

  final TranslationRepository _translationRepository;
  final Debouncer _debouncer = Debouncer(duration: const Duration(seconds: 1));

  /// Set source language for translation. Pass `null` for Auto-Detect.
  void setSourceLanguage(TranslationLanguage? language) {
    if (language == null) {
      emit(state.copyWith(clearSourceLanguage: true));
    } else {
      emit(state.copyWith(sourceLanguage: language));
    }
    if (state.inputText.trim().isNotEmpty) {
      translate(state.inputText.trim());
    }
  }

  /// Set target language for translation.
  void setTargetLanguage(TranslationLanguage language) {
    emit(state.copyWith(targetLanguage: language));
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

    emit(
      state.copyWith(
        sourceLanguage: currentTarget,
        targetLanguage: currentSource ?? .english,
        inputText: newInputText,
        targetText: hasTarget ? state.inputText : '',
      ),
    );

    if (newInputText.trim().isNotEmpty) {
      translate(newInputText.trim());
    }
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
    _debouncer.cancel();
    return super.close();
  }
}
