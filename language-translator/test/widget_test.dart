import 'package:ai_language_translator/application/lifecycle/app_lifecycle_observer.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/domain/repository/ad_repository.dart';
import 'package:ai_language_translator/domain/repository/app_tracking_repository.dart';
import 'package:ai_language_translator/local/data_source/settings_local_data_source.dart';
import 'package:ai_language_translator/local/repository_implementation/settings_repository_impl.dart';
import 'package:ai_language_translator/network/configuration/dio_configuration.dart';
import 'package:ai_language_translator/service/admob/admob_service.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/notification/fcm_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  GlobalViewModel createViewModel(SettingsLocalDataSource dataSource) {
    final viewModel = GlobalViewModel(
      AppLifecycleObserver(),
      _OfflineConnectivity(),
      AdmobService(),
      FcmService(),
      _UnusedTracking(),
      _UnusedAds(),
      SettingsRepositoryImpl(dataSource),
    );
    addTearDown(viewModel.close);
    return viewModel;
  }

  test('startup configures the local backend and optional hub clients', () {
    final configuration = DioConfiguration(
      preferences,
      PackageInfo(
        appName: 'AI Language Translator',
        packageName: 'com.hikoni.ailanguagetranslator',
        version: '1.0.0',
        buildNumber: '1',
      ),
      'test-device',
    );

    final appDio = configuration.getAppDio();
    addTearDown(appDio.close);
    final hubDio = configuration.getHubDio();
    addTearDown(hubDio.close);
    expect(appDio.options.baseUrl, 'http://127.0.0.1:8000/api/v1');
    expect(hubDio.options.baseUrl, isEmpty);
  });

  test('startup restores completed onboarding from local settings', () async {
    final dataSource = SettingsLocalDataSource(preferences);
    final firstLaunch = createViewModel(dataSource);
    await firstLaunch.startupReady;
    expect(firstLaunch.state.isOnboardingCompleted, isFalse);

    expect(await firstLaunch.completeOnboarding(), isTrue);
    expect(firstLaunch.state.isOnboardingCompleted, isTrue);

    final nextLaunch = createViewModel(dataSource);
    await nextLaunch.startupReady;
    expect(nextLaunch.state.isOnboardingCompleted, isTrue);
  });

  test('a failed save leaves onboarding incomplete for retry', () async {
    final app = createViewModel(_FailingOnboardingStorage(preferences));
    await app.startupReady;

    expect(await app.completeOnboarding(), isFalse);
    expect(app.state.isOnboardingCompleted, isFalse);
  });
}

class _FailingOnboardingStorage extends SettingsLocalDataSource {
  _FailingOnboardingStorage(super.preferences);

  @override
  Future<void> setOnboardingCompleted({bool completed = true}) async {
    throw StateError('Write failed');
  }
}

class _OfflineConnectivity implements ConnectivityService {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedTracking implements AppTrackingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedAds implements AdRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
