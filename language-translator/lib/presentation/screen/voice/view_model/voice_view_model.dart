import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/service/speech_service/speech_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@injectable
class VoiceViewModel extends BaseCubit<VoiceState> {
  VoiceViewModel(this._speechService) : super(const VoiceState());

  final SpeechService _speechService;

  Future<SpeechTranscript?> startListening({
    TranslationLanguage? sourceLanguage,
  }) async {
    if (state.isListening) return null;
    emit(
      state.copyWith(
        isListening: true,
        actionStatus: .loading,
        recognizedText: '',
        errorMessage: const Nullable(null),
      ),
    );
    try {
      final transcript = await _speechService.capture(
        language: sourceLanguage,
        onPhase: (phase) {
          if (!isClosed) {
            emit(
              state.copyWith(
                actionStatus: phase == .recording ? .listening : .loading,
                isTranscribing: phase == .processing,
              ),
            );
          }
        },
        onSoundLevel: (level) {
          if (!isClosed) emit(state.copyWith(soundLevel: level));
        },
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            recognizedText: transcript?.text ?? '',
            errorMessage: Nullable(
              transcript?.text.isEmpty == true
                  ? 'No speech was detected. Try again.'
                  : null,
            ),
          ),
        );
      }
      return transcript;
    } catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage: Nullable(
              error is StateError
                  ? error.message
                  : 'Speech recognition is unavailable.',
            ),
          ),
        );
      }
      return null;
    } finally {
      if (!isClosed) {
        emit(
          state.copyWith(
            isListening: false,
            isTranscribing: false,
            actionStatus: .initial,
          ),
        );
      }
    }
  }

  void stopListening() {
    if (state.isTranscribing) {
      _speechService.cancel();
    } else {
      _speechService.finish();
    }
  }

  void clearTranscript() => emit(state.copyWith(recognizedText: ''));

  void cancelListening() {
    if (state.isListening) _speechService.cancel();
  }

  @override
  Future<void> close() {
    cancelListening();
    return super.close();
  }
}
