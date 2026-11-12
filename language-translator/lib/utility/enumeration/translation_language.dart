enum TranslationLanguage {
  english('en', 'English'),
  japanese('ja', 'Japanese'),
  spanish('es', 'Spanish'),
  german('de', 'German'),
  french('fr', 'French'),
  chinese('zh', 'Chinese'),
  vietnamese('vi', 'Vietnamese'),
  korean('ko', 'Korean'),
  thai('th', 'Thai'),
  arabic('ar', 'Arabic'),
  russian('ru', 'Russian'),
  portuguese('pt', 'Portuguese'),
  italian('it', 'Italian'),
  hindi('hi', 'Hindi'),
  indonesian('id', 'Indonesian');

  const TranslationLanguage(this.code, this.displayName);

  final String code;
  final String displayName;

  static TranslationLanguage fromCode(String? code) {
    return TranslationLanguage.values.firstWhere(
      (e) => e.code == code,
      orElse: () => .english,
    );
  }
}
