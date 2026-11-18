class HistoryItemModel {
  const HistoryItemModel({
    required this.id,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.sourceText,
    required this.targetText,
    required this.timeAgo,
    this.isPinned = false,
  });

  final String id;
  final String sourceLanguage;
  final String targetLanguage;
  final String sourceText;
  final String targetText;
  final String timeAgo;
  final bool isPinned;

  String get languagePair => '$sourceLanguage \u2192 $targetLanguage';
  // This mock data
  static const defaultItem = HistoryItemModel(
    id: 'detail_default',
    sourceLanguage: 'English',
    targetLanguage: 'Vietnamese',
    sourceText: 'I need to go to the airport as soon as possible.',
    targetText: 'Tôi cần đến sân bay càng sớm càng tốt.',
    timeAgo: 'Just now',
  );
}
