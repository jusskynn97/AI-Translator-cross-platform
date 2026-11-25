import 'dart:async';

import 'package:ai_language_translator/utility/helper/debouncer.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';

@injectable
class VoiceViewModel extends BaseCubit<VoiceState> {
  VoiceViewModel() : super(const VoiceState());

  /// Config Debouncer to delay the translation request until the user stops typing for 500ms
  final Debouncer _debouncer = Debouncer(
    duration: const Duration(milliseconds: 500),
  );

  void startListening() {
    emit(state.copyWith(isListening: true, actionStatus: .listening));
  }

  void stopListening() {
    emit(state.copyWith(isListening: false, actionStatus: .loading));

    // Mock 1s loading then success
    Future.delayed(const Duration(seconds: 1), () {
      if (!isClosed) {
        emit(
          state.copyWith(
            actionStatus: .success,
            // TODO: Replace with actual translation result
            sourceText: 'This is a mocked translated source text.',
            targetText: 'Đây là văn bản nguồn dịch giả lập.',
          ),
        );
      }
    });
  }

  void startEditing() {
    emit(state.copyWith(actionStatus: .editing));
  }

  void onSourceTextChanged(String text) {
    emit(state.copyWith(sourceText: text));

    _debouncer.cancel();
    _debouncer.run(() => emit(state.copyWith(targetText: text)));
  }

  void clear() {
    emit(
      state.copyWith(actionStatus: .initial, sourceText: '', targetText: ''),
    );
  }

  @override
  Future<void> close() {
    _debouncer.cancel();
    return super.close();
  }
}
