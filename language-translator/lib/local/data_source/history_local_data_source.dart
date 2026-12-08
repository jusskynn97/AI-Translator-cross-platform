import 'dart:async';
import 'dart:convert';
import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/local/utility/constant/share_preference_key.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages local persistence for translation history in [SharedPreferences].
@lazySingleton
class HistoryLocalDataSource {
  HistoryLocalDataSource(this._preferences);

  final SharedPreferences _preferences;
  final StreamController<void> _historyChangeController =
      StreamController<void>.broadcast();

  Stream<void> get historyStream => _historyChangeController.stream;

  static const int _maxHistoryCount = 200;

  /// Retrieves all saved translation history items ordered by most recent first.
  List<HistoryItemModel> getHistoryList() {
    final rawJson = _preferences.getString(
      SharedPreferenceKey.translationHistory,
    );
    if (rawJson == null || rawJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map(
            (item) => HistoryItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Saves a translation history item (adds to top or updates existing item).
  Future<void> saveHistoryItem(HistoryItemModel item) async {
    final list = getHistoryList();

    // Check if an item with the exact same ID or exact same text pair exists
    final existingIndex = list.indexWhere(
      (element) =>
          element.id == item.id ||
          (element.sourceText == item.sourceText &&
              element.targetText == item.targetText &&
              element.sourceLanguage == item.sourceLanguage &&
              element.targetLanguage == item.targetLanguage),
    );

    if (existingIndex >= 0) {
      final existing = list[existingIndex];
      // Keep pinned status if it was already pinned and new item isn't explicitly pinned
      final updated = item.copyWith(
        id: existing.id,
        isPinned: existing.isPinned || item.isPinned,
        createdAt: DateTime.now(),
      );
      list.removeAt(existingIndex);
      list.insert(0, updated);
    } else {
      list.insert(0, item);
    }

    // Limit maximum history items
    final trimmedList = list.length > _maxHistoryCount
        ? list.sublist(0, _maxHistoryCount)
        : list;

    final encoded = jsonEncode(trimmedList.map((e) => e.toJson()).toList());
    await _preferences.setString(
      SharedPreferenceKey.translationHistory,
      encoded,
    );
    _historyChangeController.add(null);
  }

  /// Deletes a specific history item by ID.
  Future<void> deleteHistoryItem(String id) async {
    final list = getHistoryList();
    list.removeWhere((item) => item.id == id);
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _preferences.setString(
      SharedPreferenceKey.translationHistory,
      encoded,
    );
    _historyChangeController.add(null);
  }

  /// Toggles the pinned status of a history item.
  Future<void> togglePin(String id) async {
    final list = getHistoryList();
    final index = list.indexWhere((item) => item.id == id);
    if (index != -1) {
      final current = list[index];
      list[index] = current.copyWith(isPinned: !current.isPinned);
      final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
      await _preferences.setString(
        SharedPreferenceKey.translationHistory,
        encoded,
      );
      _historyChangeController.add(null);
    }
  }

  /// Clears all saved translation history.
  Future<void> clearHistory() async {
    await _preferences.remove(SharedPreferenceKey.translationHistory);
    _historyChangeController.add(null);
  }
}
