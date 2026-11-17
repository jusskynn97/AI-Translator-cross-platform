import 'dart:async';

import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_state.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@injectable
class HomeViewModel extends BaseCubit<HomeState> {
  HomeViewModel() : super(const HomeState());

  Timer? _inputDebounceTimer;

  bool isSingleWord(String text) {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      return false;
    }

    return normalizedText.split(RegExp(r'\s+')).length == 1;
  }

  void onInputTextChanged(String text) {
    _inputDebounceTimer?.cancel();
    _inputDebounceTimer = Timer(const Duration(seconds: 1), () {
      submitInputText(text);
    });
  }

  void submitInputText(String text) {
    final normalizedText = text.trim();

    emit(
      state.copyWith(
        status: normalizedText.isEmpty ? .initial : .success,
        errorMessage: const Nullable(null),
        inputText: normalizedText,
        shouldShowResult: normalizedText.isNotEmpty,
      ),
    );
  }

  void editInputText() {
    emit(state.copyWith(status: .initial, shouldShowResult: false));
  }

  void clearInputText() {
    emit(
      state.copyWith(
        status: .initial,
        errorMessage: const Nullable(null),
        inputText: '',
        shouldShowResult: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _inputDebounceTimer?.cancel();
    return super.close();
  }
}
