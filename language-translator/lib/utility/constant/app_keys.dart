import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// This class contains all the application keys
class AppKeys {
  const AppKeys._();

  static const iap = _IAP();
  static const admob = _AdMob();
}

/// In App Purchase keys
final class _IAP {
  const _IAP();

  // Base group subscription ID in App Store (iOS)
  final String iosBaseGroup = 'com.hikoni.ailanguagetranslator.iap.premium';

  // Base group subscription ID in Google Play Console (Android) - Max 40 chars limit
  final String androidBaseGroup = 'com.hikoni.ailanguagetranslator.iap.prem';

  // Product IDs for iOS
  String get monthly => '$iosBaseGroup.monthly';
  String get yearly => '$iosBaseGroup.yearly';

  // Base plan IDs for Android Google Play Console
  String get androidMonthlyPlanId => 'monthly';
  String get androidYearlyPlanId => 'yearly';

  /// Get active base group according to platform
  String get activeBaseGroup =>
      Platform.isAndroid ? androidBaseGroup : iosBaseGroup;

  Set<String> get productIds {
    if (Platform.isAndroid) {
      return {androidBaseGroup};
    }
    return {monthly, yearly};
  }
}

/// AdMob keys
final class _AdMob {
  const _AdMob();

  String _adUnit({required String prod, required String test}) =>
      kDebugMode ? test : prod;

  String get banner => Platform.isIOS
      ? _adUnit(
          prod: 'ca-app-pub-3940256099942544/2435281174',
          test: 'ca-app-pub-3940256099942544/2435281174',
        )
      : _adUnit(
          prod: 'ca-app-pub-3940256099942544/9214589741',
          test: 'ca-app-pub-3940256099942544/9214589741',
        );

  String get interstitial => Platform.isIOS
      ? _adUnit(
          prod: 'ca-app-pub-3940256099942544/4411468910',
          test: 'ca-app-pub-3940256099942544/4411468910',
        )
      : _adUnit(
          prod: 'ca-app-pub-3940256099942544/1033173712',
          test: 'ca-app-pub-3940256099942544/1033173712',
        );

  String get appOpen => Platform.isIOS
      ? _adUnit(
          prod: 'ca-app-pub-3940256099942544/5575463023',
          test: 'ca-app-pub-3940256099942544/5575463023',
        )
      : _adUnit(
          prod: 'ca-app-pub-3940256099942544/9257395921',
          test: 'ca-app-pub-3940256099942544/9257395921',
        );

  String get reward => Platform.isIOS
      ? _adUnit(
          prod: 'ca-app-pub-3940256099942544/1712485313',
          test: 'ca-app-pub-3940256099942544/1712485313',
        )
      : _adUnit(
          prod: 'ca-app-pub-3940256099942544/5224354917',
          test: 'ca-app-pub-3940256099942544/5224354917',
        );

  String get native => Platform.isIOS
      ? _adUnit(
          prod: 'ca-app-pub-3940256099942544/3986624511',
          test: 'ca-app-pub-3940256099942544/3986624511',
        )
      : _adUnit(
          prod: 'ca-app-pub-3940256099942544/2247696110',
          test: 'ca-app-pub-3940256099942544/2247696110',
        );
}
