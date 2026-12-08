import 'dart:developer';
import 'dart:ui';
import 'package:ai_language_translator/domain/repository/ad_repository.dart';
import 'package:ai_language_translator/domain/repository/app_tracking_repository.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/service/admob/admob_service.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/notification/fcm_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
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
    this._fcmService,
    this._appTrackingRepository,
    this._adRepository,
    this._settingRepository,
  ) : super(const GlobalViewModelState()) {
    _initialize();
  }

  final AppLifecycleObserver _lifecycleObserver;
  final ConnectivityService _connectivityService;
  final AdmobService _admobService;
  final FcmService _fcmService;
  final AppTrackingRepository _appTrackingRepository;
  final AdRepository _adRepository;
  final SettingsRepository _settingRepository;

  bool get isPro => state.isPro;

  StreamSubscription? _lifecycleSubscription;
  StreamSubscription? _fcmTokenSubscription;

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
    await _loadStatusAccount();
    await _loadOnboardingStatus();
    await _initAdmob();

    if (!isPro) {
      _loadFullscreenAdFrequency();
      _startAppOpenAdLifecycle();
    }

    _trackInstallAndUpdateToken();
    _observeConnectivity();
  }

  /// Persist onboarding completion to local storage and state.
  Future<void> completeOnboarding() async {
    await _settingRepository.setOnboardingCompleted();
    emit(state.copyWith(isOnboardingCompleted: true));
  }

  /// Sync the user's Pro status from the user profile API into global state.
  void updateAccountType(AccessLevel accessLevel) {
    final isPro = accessLevel == .pro;

    if (state.accountType != accessLevel) {
      _admobService.updateProStatus(isPro);
      emit(state.copyWith(accountType: accessLevel));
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
        Future.delayed(const Duration(milliseconds: 500), () {
          resumeAdOpenTrigger();
        });
        onDismiss?.call();
      },
    );

    emit(state.copyWith(showInterstitialAd: false));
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
        Future.delayed(const Duration(milliseconds: 500), () {
          resumeAdOpenTrigger();
        });
      },
      onFailedToShow: () {
        onFailedToShow?.call();
        resumeAdOpenTrigger();
      },
    );
  }

  /// Fetches a cross-promotion advertisement from the Central Hub.
  Future<void> loadCrossPromotionAd() async {
    if (state.isPro) return;

    final result = await _adRepository.getCrossPromotionAd();
    if (state.isPro) return;

    if (result is Success<Advertisement>) {
      emit(state.copyWith(advertisement: Nullable(result.data)));
    }
  }

  /// Clears active advertisement from state.
  void clearAdvertisement() {
    emit(state.copyWith(advertisement: const Nullable(null)));
  }

  /// Sends an interaction event (click, skip) for an advertisement.
  Future<void> sendAdEvent({
    required String targetAppId,
    required AdEvent event,
  }) async {
    await _adRepository.sendAdEvent(targetAppId: targetAppId, event: event);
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
        if (!isPro && state.shouldShowInterstitialAd != true) {
          _admobService.showAppOpenAd();
        }
      }
    });
    _admobService.preloadAppOpenAd(showAfterLoad: true);
    _admobService.preloadInterstitialAd();
  }

  /// Track install/open event with FCM token
  Future<void> _trackInstallAndUpdateToken() async {
    _fcmService.init();

    // Get current token and send install event for first time open app
    final token = await _fcmService.getToken();
    log('Fcm Token: $token');
    await _appTrackingRepository.sendInstallEvent(fcmToken: token);

    // Update token if it is changed
    _fcmTokenSubscription?.cancel();
    _fcmTokenSubscription = _fcmService.onTokenRefresh.listen((token) {
      _appTrackingRepository.sendInstallEvent(fcmToken: token);
    });
  }

  Future<void> _loadFullscreenAdFrequency() async {
    final result = await _adRepository.getFullscreenAdFrequency();
    switch (result) {
      case Success(data: final frequency):
        _admobService.fullscreenAdRandomness = frequency;
        break;
      case Error():
        break;
    }
  }

  Future<void> _loadStatusAccount() async {
    final isPro = _settingRepository.isPro;
    final expiryTime = _settingRepository.expiryTime;

    if (isPro && expiryTime != null) {
      if (DateTime.now().isAfter(expiryTime)) {
        // Subscription has expired client-side
        await _settingRepository.setProStatus(false);
        setAccountType(.free);
      } else {
        setAccountType(.pro);
      }
    } else if (isPro) {
      setAccountType(.pro);
    }
  }

  Future<void> _loadOnboardingStatus() async {
    final onboardingResult = await _settingRepository
        .getIsOnboardingCompleted();
    if (onboardingResult case Success<bool> success) {
      emit(state.copyWith(isOnboardingCompleted: success.data));
    }
  }
}
