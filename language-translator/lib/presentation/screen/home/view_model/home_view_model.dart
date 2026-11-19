import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_state.dart';
import 'package:ai_language_translator/utility/extension/string.dart';
import 'package:ai_language_translator/utility/helper/debouncer.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@injectable
class HomeViewModel extends BaseCubit<HomeState> {
  HomeViewModel() : super(const HomeState());

  final Debouncer _debouncer = Debouncer(duration: const Duration(seconds: 1));

  bool isSingleWord(String text) => text.isSingleWord;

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
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: .success,
            actionStatus: .success,
            errorMessage: const Nullable(null),
            inputText: normalizedText,
            targetText: normalizedText,
          ),
        );
      }
    });
  }

  void submitInputText(String text) {
    final normalizedText = text.trim();

    emit(
      state.copyWith(
        status: normalizedText.isEmpty ? .initial : .success,
        actionStatus: normalizedText.isEmpty ? .initial : .success,
        errorMessage: const Nullable(null),
        inputText: normalizedText,
        targetText: normalizedText,
      ),
    );
  }

  void editInputText() {
    emit(state.copyWith(actionStatus: .editing));
  }

  void clearInputText() {
    _debouncer.cancel();
    emit(
      state.copyWith(
        status: .initial,
        actionStatus: .initial,
        errorMessage: const Nullable(null),
        inputText: '',
        targetText: '',
      ),
    );
  }

  @override
  Future<void> close() {
    _debouncer.cancel();
    return super.close();
  }
}
