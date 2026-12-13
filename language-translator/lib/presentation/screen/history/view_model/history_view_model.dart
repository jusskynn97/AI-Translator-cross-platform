import 'dart:async';

import 'package:ai_language_translator/domain/repository/history_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_state.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class HistoryViewModel extends BaseCubit<HistoryState> {
  HistoryViewModel(this._historyRepository) : super(const HistoryState()) {
    loadHistory();
    _historySubscription = _historyRepository.historyStream.listen((_) {
      loadHistory();
    });
  }

  final HistoryRepository _historyRepository;
  StreamSubscription<void>? _historySubscription;

  /// Loads the latest history records from the repository.
  Future<void> loadHistory({bool showLoading = false}) async {
    await handleCallData(
      apiCall: _historyRepository.getHistoryItems(),
      showLoading: showLoading,
      onSuccess: (items) async {
        emit(
          state.copyWith(
            status: .success,
            allItems: items,
            errorMessage: const Nullable(null),
          ),
        );
      },
      onError: (error, message, detail) {
        emit(
          state.copyWith(
            status: .failure,
            errorMessage: Nullable(message ?? 'Failed to load history'),
          ),
        );
      },
    );
  }

  /// Updates the search query to filter history items.
  void search(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  /// Clears the active search query.
  void clearSearch() {
    emit(state.copyWith(searchQuery: ''));
  }

  /// Toggles the pinned/favorite status of a history item.
  Future<void> togglePin(String id) async {
    final updatedList = state.allItems.map((item) {
      if (item.id == id) {
        return item.copyWith(isPinned: !item.isPinned);
      }
      return item;
    }).toList();

    emit(state.copyWith(allItems: updatedList));
    await _historyRepository.togglePin(id);
  }

  /// Deletes a specific history item.
  Future<void> deleteItem(String id) async {
    final updatedList = state.allItems.where((item) => item.id != id).toList();
    emit(state.copyWith(allItems: updatedList));
    await _historyRepository.deleteHistoryItem(id);
  }

  /// Clears all saved translation history.
  Future<void> clearAll() async {
    emit(state.copyWith(allItems: const []));
    await _historyRepository.clearHistory();
  }

  @override
  Future<void> close() {
    _historySubscription?.cancel();
    return super.close();
  }
}
