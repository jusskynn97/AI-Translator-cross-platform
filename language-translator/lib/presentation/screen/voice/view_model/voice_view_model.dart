import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:injectable/injectable.dart';

@injectable
class VoiceViewModel extends BaseCubit<VoiceState> {
  VoiceViewModel() : super(const VoiceState());
  // Todo: This value will remove,
  static const String defaultMockTranscript =
      'Where is the nearest train station...';

  void startListening() {
    emit(state.copyWith(isListening: true, actionStatus: .listening));
  }

  void stopListening() {
    emit(state.copyWith(isListening: false, actionStatus: .initial));
  }
}
