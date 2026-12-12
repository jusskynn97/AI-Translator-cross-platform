import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:developer';
import 'dart:ui';
import 'package:ai_language_translator/domain/repository/ad_repository.dart';
import 'package:ai_language_translator/domain/repository/app_tracking_repository.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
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
    startupReady = _loadStartupState();
    unawaited(_initializeServices());
  }

  final AppLifecycleObserver _lifecycleObserver;
  final ConnectivityService _connectivityService;
  final AdmobService _admobService;
  final FcmService _fcmService;
  final AppTrackingRepository _appTrackingRepository;
  final AdRepository _adRepository;
  final SettingsRepository _settingRepository;

  late final Future<void> startupReady;

  bool get isPro => state.isPro;

  StreamSubscription? _lifecycleSubscription;
  StreamSubscription? _fcmTokenSubscription;

  StreamSubscription<bool>? _connectivitySubscription;

  /// Checks the connection once immediately, then keeps [state.isOnline] in
  /// sync with the device's real connectivity for as long as the app runs.
  Future<void> _observeConnectivity() async {
    final isOnline = await _connectivityService.isOnline;
    if (isClosed) return;
    emit(state.copyWith(isOnline: isOnline));

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivityService.onStatusChanged.listen((
      isOnline,
    ) {
      if (isOnline != state.isOnline) {
        emit(state.copyWith(isOnline: isOnline));
      }
    });
  }

  Future<void> _loadStartupState() async {
    await _loadOnboardingStatus();
    if (isClosed) return;
    try {
      await _loadStatusAccount();
    } catch (error) {
      log('Could not restore access level', error: error);
    }
  }

  Future<void> _initializeServices() async {
    await startupReady;
    if (isClosed) return;
    unawaited(_observeConnectivity());
    unawaited(_trackInstallAndUpdateToken());
    if (!NetworkConfiguration.adsEnabled) return;

    try {
      await _initAdmob();
      if (!isClosed && !isPro) {
        if (NetworkConfiguration.hubApiUrl.isNotEmpty) {
          unawaited(_loadFullscreenAdFrequency());
        }
        _startAppOpenAdLifecycle();
      }
    } catch (error) {
      log('AdMob initialization failed', error: error);
    }
  }

  /// Persist onboarding completion to local storage and state.
  Future<bool> completeOnboarding() async {
    final result = await _settingRepository.setOnboardingCompleted();
    if (result is! Success<void> || isClosed) return false;
    emit(state.copyWith(isOnboardingCompleted: true));
    return true;
  }

  Future<bool> setDemoPremium(bool enabled) async {
    try {
      await _settingRepository.setProStatus(enabled);
    } catch (_) {
      return false;
    }
    if (isClosed) return false;
    updateAccountType(enabled ? .pro : .free);
    return true;
  }

  /// Sync the user's Pro status from the user profile API into global state.
  void updateAccountType(AccessLevel accessLevel) {
    final isPro = accessLevel == .pro;

    if (state.accountType != accessLevel) {
      emit(state.copyWith(accountType: accessLevel));
      if (!NetworkConfiguration.adsEnabled) return;
      _admobService.updateProStatus(isPro);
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
    _fcmTokenSubscription?.cancel();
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
    if (!NetworkConfiguration.adsEnabled ||
        NetworkConfiguration.hubApiUrl.isEmpty ||
        state.isPro) {
      return;
    }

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
    if (isClosed) return;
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
    final hasHub = NetworkConfiguration.hubApiUrl.isNotEmpty;
    if (FcmService.isAvailable) {
      try {
        await _fcmService.init();
        if (isClosed) return;
        final token = await _fcmService.getToken();
        _fcmTokenSubscription = _fcmService.onTokenRefresh.listen((token) {
          unawaited(_registerNotificationToken(token));
        });
        if (token != null) unawaited(_registerNotificationToken(token));
        if (hasHub) {
          await _appTrackingRepository.sendInstallEvent(fcmToken: token);
        }
      } catch (error) {
        log('Messaging initialization failed', error: error);
      }
    } else if (hasHub) {
      await _appTrackingRepository.sendInstallEvent();
    }
  }

  Future<void> _registerNotificationToken(String token) async {
    if (NetworkConfiguration.apiUrl.isEmpty) return;
    final prefs = GetIt.I<SharedPreferences>();
    const key = 'fcm_installation_id';
    final installation = prefs.getString(key) ?? const Uuid().v4();
    try {
      if (!await prefs.setString(key, installation)) return;
      await GetIt.I<Dio>(instanceName: 'appDio').post<void>(
        '/notifications/installations/',
        data: {'installation_id': installation, 'fcm_token': token},
      );
    } catch (_) {
      log('Notification token registration will retry on next app start.');
    }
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
    if (!isClosed) setAccountType(isPro ? .pro : .free);
  }

  Future<void> _loadOnboardingStatus() async {
    final onboardingResult = await _settingRepository
        .getIsOnboardingCompleted();
    if (isClosed) return;
    if (onboardingResult case Success<bool> success) {
      emit(state.copyWith(isOnboardingCompleted: success.data));
    }
  }
}
