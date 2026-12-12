import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class HistoryRepository {
  /// Emits whenever the local history items are modified.
  Future<void> recordTranslation({
    required String source,
    required String target,
    required String original,
    required String translated,
    bool onDevice = false,
  });

  Stream<void> get historyStream;

  /// Retrieves all saved translation history items.
  Future<Result<List<HistoryItemModel>>> getHistoryItems();

  /// Saves a translation history item.
  Future<Result<void>> saveHistoryItem(HistoryItemModel item);

  /// Deletes a specific translation history item by ID.
  Future<Result<void>> deleteHistoryItem(String id);

  /// Toggles the pin/favorite state of a translation history item.
  Future<Result<void>> togglePin(String id);

  /// Clears all translation history.
  Future<Result<void>> clearHistory();
}
