import 'dart:ui';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/lifecycle/app_lifecycle_observer.dart';
import 'package:ai_language_translator/utility/enumeration/access_level.dart';
import 'package:ai_language_translator/utility/enumeration/app_language.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
part 'global_state.dart';

@lazySingleton
class GlobalViewModel extends Cubit<GlobalViewModelState> {
  GlobalViewModel(this._lifecycleObserver, this._connectivityService)
    : super(const GlobalViewModelState()) {
    _observeConnectivity();
  }

  final AppLifecycleObserver _lifecycleObserver;
  final ConnectivityService _connectivityService;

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
  Future<void> initialize() async {
    if (!isPro) {
      _startAppOpenAdLifecycle();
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
    // _admobService.preloadAppOpenAd(showAfterLoad: true);
    // _admobService.preloadInterstitialAd();
  }
}
