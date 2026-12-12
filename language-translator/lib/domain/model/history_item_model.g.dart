// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HistoryItemModel _$HistoryItemModelFromJson(Map<String, dynamic> json) =>
    HistoryItemModel(
      id: json['id'] as String,
      sourceLanguage: json['sourceLanguage'] as String,
      targetLanguage: json['targetLanguage'] as String,
      sourceText: json['sourceText'] as String,
      targetText: json['targetText'] as String,
      timeAgo: json['timeAgo'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      isPinned: json['isPinned'] as bool? ?? false,
      onDevice: json['onDevice'] as bool? ?? false,
    );

Map<String, dynamic> _$HistoryItemModelToJson(HistoryItemModel instance) =>
    <String, dynamic>{
      'onDevice': instance.onDevice,
      'id': instance.id,
      'sourceLanguage': instance.sourceLanguage,
      'targetLanguage': instance.targetLanguage,
      'sourceText': instance.sourceText,
      'targetText': instance.targetText,
      'timeAgo': instance.timeAgo,
      'createdAt': instance.createdAt?.toIso8601String(),
      'isPinned': instance.isPinned,
    };
