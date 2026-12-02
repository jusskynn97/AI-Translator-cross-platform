part of 'translation_view_model.dart';

final class TranslationState extends BaseState {
  const TranslationState({
    super.status,
    super.errorMessage,
    this.sourceLanguage,
    this.targetLanguage = .vietnamese,
    this.actionStatus = .initial,
    this.inputText = '',
    this.targetText = '',
    this.translationResult,
    this.speakingLanguageType,
  });

  /// Source language for translation. `null` means Auto-Detect.
  final TranslationLanguage? sourceLanguage;

  /// Target language for translation.
  final TranslationLanguage targetLanguage;

  /// Status of the translation action (initial, loading, success, failure, editing).
  final ActionStatus actionStatus;

  /// The input / source text to translate.
  final String inputText;

  /// The translated target text.
  final String targetText;

  /// The full translation result domain model.
  final TranslationResult? translationResult;

  /// Which [LanguageType] panel is currently speaking via TTS, if any.
  /// `null` means nothing is speaking.
  final LanguageType? speakingLanguageType;

  /// Whether the given [languageType] panel is currently speaking.
  bool isSpeaking(LanguageType languageType) =>
      speakingLanguageType == languageType;

  @override
  TranslationState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    TranslationLanguage? sourceLanguage,
    bool clearSourceLanguage = false,
    TranslationLanguage? targetLanguage,
    ActionStatus? actionStatus,
    String? inputText,
    String? targetText,
    Nullable<TranslationResult>? translationResult,
    Nullable<LanguageType>? speakingLanguageType,
  }) {
    return TranslationState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      sourceLanguage: clearSourceLanguage
          ? null
          : (sourceLanguage ?? this.sourceLanguage),
      targetLanguage: targetLanguage ?? this.targetLanguage,
      actionStatus: actionStatus ?? this.actionStatus,
      inputText: inputText ?? this.inputText,
      targetText: targetText ?? this.targetText,
      translationResult: translationResult == null
          ? this.translationResult
          : translationResult.value,
      speakingLanguageType: speakingLanguageType == null
          ? this.speakingLanguageType
          : speakingLanguageType.value,
    );
  }
}
