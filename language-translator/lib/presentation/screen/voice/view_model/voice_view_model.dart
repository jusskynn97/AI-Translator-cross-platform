import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

@injectable
class VoiceViewModel extends BaseCubit<VoiceState> {
  VoiceViewModel() : super(const VoiceState());

  void startListening() {
    emit(state.copyWith(isListening: true, status: .loading));
  }

  void stopListening() {
    emit(
      state.copyWith(
        isListening: false,
        status: .success,
        transcript: const Nullable(null),
      ),
    );
  }
}
