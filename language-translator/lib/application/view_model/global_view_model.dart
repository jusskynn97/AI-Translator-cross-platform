import 'dart:ui';
import 'package:ai_language_translator/service/admob/admob_service.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/lifecycle/app_lifecycle_observer.dart';
import 'package:ai_language_translator/utility/enumeration/access_level.dart';
import 'package:ai_language_translator/utility/enumeration/app_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
part 'global_state.dart';

@lazySingleton
class GlobalViewModel extends Cubit<GlobalViewModelState> {
  GlobalViewModel(
    this._lifecycleObserver,
    this._connectivityService,
    this._admobService,
  ) : super(const GlobalViewModelState()) {
    _initialize();
  }

  final AppLifecycleObserver _lifecycleObserver;
  final ConnectivityService _connectivityService;
  final AdmobService _admobService;

  bool get isPro => state.isPro;

  StreamSubscription? _lifecycleSubscription;
  StreamSubscription<bool>? _connectivitySubscription;

  /// Checks the connection once immediately, then keeps [state.isOnline] in
  /// sync with the device's real connectivity for as long as the app runs.
  Future<void> _observeConnectivity() async {
    emit(state.copyWith(isOnline: await _connectivityService.isOnline));

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivityService.onStatusChanged.listen((
      isOnline,
    ) {
      if (isOnline != state.isOnline) {
        emit(state.copyWith(isOnline: isOnline));
      }
    });
  }

  /// Initialize global data
  Future<void> _initialize() async {
    _observeConnectivity();

    await _initAdmob();

    if (!isPro) {
      _startAppOpenAdLifecycle();
    }
  }

  /// Sync the user's Pro status from the user profile API into global state.
  void updateAccountType(bool isPro) {
    final level = isPro ? AccessLevel.pro : AccessLevel.free;
    if (state.accountType != level) {
      _admobService.updateProStatus(isPro);
      emit(state.copyWith(accountType: level));
      // If user just became Pro, stop observing lifecycle for app-open ads.
      if (isPro) {
        _lifecycleSubscription?.cancel();
      } else {
        // If user reverted to Free (e.g. subscription expired), restart.
        _startAppOpenAdLifecycle();
      }
    }
  }

  /// Set account type
  void setAccountType(AccessLevel accessLevel) {
    emit(state.copyWith(accountType: accessLevel));
  }

  /// Set source language for translation. Pass `null` for Auto-Detect.
  void setSourceLanguage(TranslationLanguage? language) {
    if (language == null) {
      emit(state.copyWith(clearSourceLanguage: true));
    } else {
      emit(state.copyWith(sourceLanguage: language));
    }
  }

  /// Set target language for translation.
  void setTargetLanguage(TranslationLanguage language) {
    emit(state.copyWith(targetLanguage: language));
  }

  /// Swap source and target languages.
  void swapLanguages() {
    final currentSource = state.sourceLanguage;
    final currentTarget = state.targetLanguage;
    emit(
      state.copyWith(
        sourceLanguage: currentTarget,
        targetLanguage: currentSource ?? .english,
      ),
    );
  }

  /// Mark the session as old (no longer a new session)
  void consumeNewSession() {
    emit(state.copyWith(isNewSession: false));
  }

  /// Pause trigger to show App Open Ad
  void pauseAdOpenTrigger() {
    _lifecycleObserver.lockAdTrigger();
  }

  /// Resume trigger to show App Open Ad
  void resumeAdOpenTrigger() {
    _lifecycleObserver.unlockAdTrigger();
  }

  @override
  Future<void> close() {
    _lifecycleSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _lifecycleObserver.dispose();
    return super.close();
  }

  /// Creates and returns a [BannerAd]. Delegates entirely to [AdmobService]
  /// so callers (e.g. [BannerAdWidget]) never import [AdmobService] directly.
  BannerAd createBannerAd({
    required AdSize adSize,
    VoidCallback? onLoaded,
    ValueChanged<LoadAdError>? onFailed,
  }) => _admobService.createBannerAd(
    adSize: adSize,
    onLoaded: onLoaded,
    onFailed: onFailed,
  );

  /// Disposes a [BannerAd] created via [createBannerAd].
  void disposeBannerAd(BannerAd? ad) => _admobService.disposeBannerAd(ad);

  /// Creates and returns a [NativeAd]. Delegates entirely to [AdmobService].
  NativeAd createNativeAd({
    required NativeTemplateStyle nativeTemplateStyle,
    VoidCallback? onLoaded,
    ValueChanged<LoadAdError>? onFailed,
  }) => _admobService.createNativeAd(
    nativeTemplateStyle: nativeTemplateStyle,
    onLoaded: onLoaded,
    onFailed: onFailed,
  );

  /// Disposes a [NativeAd] created via [createNativeAd].
  void disposeNativeAd(NativeAd? ad) => _admobService.disposeNativeAd(ad);

  /// Show interstitial ad with callback when ad is dismissed
  Future<void> showInterstitialAd({VoidCallback? onDismiss}) async {
    pauseAdOpenTrigger();

    emit(state.copyWith(showInterstitialAd: true));

    await _admobService.showInterstitialAd(
      onDismiss: () {
        resumeAdOpenTrigger();

        emit(state.copyWith(showInterstitialAd: false));
        onDismiss?.call();
      },
    );
  }

  /// Preload a rewarded ad so it is ready to show instantly.
  void preloadRewardedAd() => _admobService.preloadRewardedAd();

  /// Show a rewarded ad. [onRewarded] fires when the user earns the reward
  /// (i.e. watched to completion). [onDismiss] fires after the ad closes.
  /// [onFailedToShow] fires if no ad is available.
  void showRewardedAd({
    required VoidCallback onRewarded,
    VoidCallback? onDismiss,
    VoidCallback? onFailedToShow,
  }) {
    pauseAdOpenTrigger();

    _admobService.showRewardedAd(
      onRewarded: onRewarded,
      onDismiss: () {
        onDismiss?.call();
        resumeAdOpenTrigger();
      },
      onFailedToShow: () {
        onFailedToShow?.call();
        resumeAdOpenTrigger();
      },
    );
  }

  /// Initialize admob once on app start
  Future<void> _initAdmob() async {
    await _admobService.init(isPro);
    // Signal that AdmobService is ready so banner ads can load safely
    emit(state.copyWith(isAdmobReady: !isPro));
  }

  /// Start app open ad lifecycle
  void _startAppOpenAdLifecycle() async {
    _lifecycleObserver.startObserving();

    // Listen for resume events
    _lifecycleSubscription?.cancel();
    _lifecycleSubscription = _lifecycleObserver.onLifecycleChange.listen((
      lifecycleState,
    ) {
      if (lifecycleState == .resumed &&
          _lifecycleObserver.canTriggerAdOnResume) {
        // Only show Ad if still a normal user (double check)
        if (!state.isPro) {
          // TODO: Uncomment when Admob Service is ready
          // _admobService.showAppOpenAd();
        }
      }
    });
    // TODO: Uncomment when Admob Service is ready
    _admobService.preloadAppOpenAd(showAfterLoad: true);
    _admobService.preloadInterstitialAd();
  }
}
