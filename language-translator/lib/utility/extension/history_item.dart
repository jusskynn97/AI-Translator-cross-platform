import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/domain/model/history_item_model.dart';

extension HistoryItemModelExtension on HistoryItemModel {
  String get languagePair =>
      '${languageLabel(sourceLanguage)} → ${languageLabel(targetLanguage)}';

  String languageLabel(String code) =>
      TranslationLanguage.values
          .where((language) => language.code == code)
          .firstOrNull
          ?.displayName ??
      code;

  String get timeAgoDisplay {
    if (timeAgo != null && timeAgo!.isNotEmpty) {
      return timeAgo!;
    }
    if (createdAt == null) {
      return 'Just now';
    }
    final now = DateTime.now();
    final difference = now.difference(createdAt!);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? "min" : "mins"} ago';
    } else if (difference.inHours < 24 && createdAt!.toLocal().day == now.day) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? "hour" : "hours"} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays == 0 ? 1 : difference.inDays;
      return '$days ${days == 1 ? "day" : "days"} ago';
    } else {
      return '${createdAt!.toLocal().year}-${createdAt!.toLocal().month.toString().padLeft(2, '0')}-${createdAt!.toLocal().day.toString().padLeft(2, '0')}';
    }
  }

  bool get isToday {
    if (createdAt == null) return true;
    final now = DateTime.now();
    return createdAt!.toLocal().year == now.year &&
        createdAt!.toLocal().month == now.month &&
        createdAt!.toLocal().day == now.day;
  }
}
