part of 'global_view_model.dart';

final class GlobalViewModelState {
  const GlobalViewModelState({
    this.accountType = .free,
    this.isAdmobReady = false,
    this.errorMessage,
    this.language = .english,
    this.sourceLanguage,
    this.targetLanguage = .vietnamese,
    this.isOnboardingCompleted = false,
    this.isNewSession = true,
    this.shouldShowInterstitialAd,
    this.isOnline = true,
  });

  /// The current account type of the user.
  final AccessLevel accountType;

  /// Whether Admob is ready to use.
  final bool isAdmobReady;

  /// Error message if any.
  final String? errorMessage;

  /// The current app language stored in global state.
  final AppLanguage language;

  /// Locale derived from selected app language.
  Locale get locale => language.locale;

  /// Source language for translation. `null` means Auto-Detect.
  final TranslationLanguage? sourceLanguage;

  /// Target language for translation.
  final TranslationLanguage targetLanguage;

  /// Check if onboarding has been completed.
  final bool isOnboardingCompleted;

  /// Check if this is a new session of the app.
  final bool isNewSession;

  /// Whether the current user has a Pro account.
  bool get isPro => accountType == .pro;

  /// Flag to show interstitial ad
  final bool? shouldShowInterstitialAd;

  /// Whether the device currently has network connectivity. Kept up to date
  /// by `ConnectivityService` via `GlobalViewModel`, so any widget can show
  /// an offline indicator by watching this instead of checking connectivity
  /// itself.
  final bool isOnline;

  GlobalViewModelState copyWith({
    AccessLevel? accountType,
    bool? isAdmobReady,
    bool? isOnboardingCompleted,
    bool? isNewSession,
    AppLanguage? language,
    TranslationLanguage? sourceLanguage,
    bool clearSourceLanguage = false,
    TranslationLanguage? targetLanguage,
    Nullable<String>? errorMessage,
    bool? showInterstitialAd,
    bool? isOnline,
  }) {
    return GlobalViewModelState(
      accountType: accountType ?? this.accountType,
      isAdmobReady: isAdmobReady ?? this.isAdmobReady,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
      isNewSession: isNewSession ?? this.isNewSession,
      language: language ?? this.language,
      sourceLanguage: clearSourceLanguage
          ? null
          : (sourceLanguage ?? this.sourceLanguage),
      targetLanguage: targetLanguage ?? this.targetLanguage,
      shouldShowInterstitialAd: showInterstitialAd,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}
