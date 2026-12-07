part of 'global_view_model.dart';

final class GlobalViewModelState {
  const GlobalViewModelState({
    this.accountType = .free,
    this.isAdmobReady = false,
    this.errorMessage,
    this.language = .english,
    this.isOnboardingCompleted = false,
    this.isNewSession = true,
    this.shouldShowInterstitialAd,
    this.isOnline = true,
    this.advertisement,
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

  /// Active cross-promotion advertisement if loaded.
  final Advertisement? advertisement;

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
    Nullable<LanguageType>? speakingLanguageType,
    Nullable<Advertisement>? advertisement,
  }) {
    return GlobalViewModelState(
      accountType: accountType ?? this.accountType,
      isAdmobReady: isAdmobReady ?? this.isAdmobReady,
      isOnboardingCompleted:
          isOnboardingCompleted ?? this.isOnboardingCompleted,
      isNewSession: isNewSession ?? this.isNewSession,
      language: language ?? this.language,
      shouldShowInterstitialAd: showInterstitialAd,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      isOnline: isOnline ?? this.isOnline,
      advertisement: advertisement == null
          ? this.advertisement
          : advertisement.value,
    );
  }
}
