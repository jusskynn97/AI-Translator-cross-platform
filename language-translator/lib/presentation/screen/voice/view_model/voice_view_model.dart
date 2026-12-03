import 'dart:async';

import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/service/speech_service/speech_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@injectable
class VoiceViewModel extends BaseCubit<VoiceState> {
  VoiceViewModel(this._speechService) : super(const VoiceState());

  final SpeechService _speechService;

  /// Starts listening to the user's voice for the given [sourceLanguage].
  /// Listening will remain active continuously until the user explicitly calls [stopListening].
  Future<void> startListening({TranslationLanguage? sourceLanguage}) async {
    emit(
      state.copyWith(
        isListening: true,
        actionStatus: .listening,
        status: .loading,
        recognizedText: '',
        errorMessage: const Nullable(null),
      ),
    );

    final localeId = _speechService.mapLanguageToLocale(sourceLanguage);
    debugPrint('[VoiceViewModel] startListening with locale: $localeId');

    await _speechService.startListening(
      localeId: localeId,
      onResult: (words, isFinal) {
        emit(state.copyWith(recognizedText: words, status: .success));
      },
      onSoundLevelChange: (level) {
        emit(state.copyWith(soundLevel: level));
      },
      onError: (error) {
        debugPrint('[VoiceViewModel] speech error: $error');
        emit(
          state.copyWith(
            isListening: false,
            actionStatus: .failure,
            status: .failure,
            errorMessage: Nullable(error),
          ),
        );
      },
    );
  }

  /// Stops speech listening and returns the final recognized text.
  /// This is called when the user taps the voice button again to finish.
  Future<String> stopListening() async {
    final finalText = await _speechService.stopListening();
    emit(state.copyWith(isListening: false, actionStatus: .initial));
    return finalText.isNotEmpty ? finalText : state.recognizedText.trim();
  }

  /// Cancels listening and resets the recognized text.
  Future<void> cancelListening() async {
    await _speechService.cancelListening();
    emit(
      state.copyWith(
        isListening: false,
        actionStatus: .initial,
        recognizedText: '',
      ),
    );
  }

  /// Clears recognized transcript.
  void clearTranscript() {
    emit(state.copyWith(recognizedText: ''));
  }

  @override
  Future<void> close() {
    _speechService.cancelListening();
    return super.close();
  }
}
