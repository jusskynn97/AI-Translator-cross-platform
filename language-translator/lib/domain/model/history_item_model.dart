import 'package:json_annotation/json_annotation.dart';

part 'history_item_model.g.dart';

@JsonSerializable()
class HistoryItemModel {
  const HistoryItemModel({
    required this.id,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.sourceText,
    required this.targetText,
    this.timeAgo,
    this.createdAt,
    this.isPinned = false,
    this.onDevice = false,
  });

  final bool onDevice;
  final String id;
  final String sourceLanguage;
  final String targetLanguage;
  final String sourceText;
  final String targetText;
  final String? timeAgo;
  final DateTime? createdAt;
  @JsonKey(defaultValue: false)
  final bool isPinned;

  HistoryItemModel copyWith({
    String? id,
    String? sourceLanguage,
    String? targetLanguage,
    String? sourceText,
    String? targetText,
    String? timeAgo,
    DateTime? createdAt,
    bool? isPinned,
  }) {
    return HistoryItemModel(
      onDevice: onDevice,
      id: id ?? this.id,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      sourceText: sourceText ?? this.sourceText,
      targetText: targetText ?? this.targetText,
      timeAgo: timeAgo ?? this.timeAgo,
      createdAt: createdAt ?? this.createdAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  factory HistoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$HistoryItemModelToJson(this);

  static const defaultItem = HistoryItemModel(
    id: 'detail_default',
    sourceLanguage: 'English',
    targetLanguage: 'Vietnamese',
    sourceText: 'I need to go to the airport as soon as possible.',
    targetText: 'Tôi cần đến sân bay càng sớm càng tốt.',
    timeAgo: 'Just now',
  );
}
