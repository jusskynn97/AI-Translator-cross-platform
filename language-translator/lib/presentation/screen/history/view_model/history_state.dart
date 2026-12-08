import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/extension/history_item.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class HistoryState extends BaseState {
  const HistoryState({
    super.status = .initial,
    super.errorMessage,
    this.allItems = const [],
    this.searchQuery = '',
  });

  final List<HistoryItemModel> allItems;
  final String searchQuery;

  /// Returns items filtered by [searchQuery] in source/target text or language.
  List<HistoryItemModel> get filteredItems {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return allItems;
    }
    return allItems.where((item) {
      return item.sourceText.toLowerCase().contains(query) ||
          item.targetText.toLowerCase().contains(query) ||
          item.sourceLanguage.toLowerCase().contains(query) ||
          item.targetLanguage.toLowerCase().contains(query);
    }).toList();
  }

  /// Pinned / starred items among filtered items.
  List<HistoryItemModel> get pinnedItems =>
      filteredItems.where((item) => item.isPinned).toList();

  /// Items created today that are not pinned.
  List<HistoryItemModel> get todayItems =>
      filteredItems.where((item) => !item.isPinned && item.isToday).toList();

  /// Items created before today that are not pinned.
  List<HistoryItemModel> get moreItems =>
      filteredItems.where((item) => !item.isPinned && !item.isToday).toList();

  /// Top recent items for home screen or quick preview.
  List<HistoryItemModel> get recentItems => allItems.take(5).toList();

  bool get isEmpty => allItems.isEmpty;

  bool get hasNoSearchResults =>
      allItems.isNotEmpty && searchQuery.isNotEmpty && filteredItems.isEmpty;

  @override
  HistoryState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    List<HistoryItemModel>? allItems,
    String? searchQuery,
  }) {
    return HistoryState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      allItems: allItems ?? this.allItems,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
