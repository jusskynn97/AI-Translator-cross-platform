// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:ai_language_translator/application/dependency_injection/dependency_injection.dart'
    as _i1061;
import 'package:ai_language_translator/application/lifecycle/app_lifecycle_observer.dart'
    as _i461;
import 'package:ai_language_translator/application/view_model/global_view_model.dart'
    as _i712;
import 'package:ai_language_translator/application/view_model/translation_view_model.dart'
    as _i1015;
import 'package:ai_language_translator/domain/repository/ad_repository.dart'
    as _i332;
import 'package:ai_language_translator/domain/repository/app_tracking_repository.dart'
    as _i752;
import 'package:ai_language_translator/domain/repository/auth_repository.dart'
    as _i14;
import 'package:ai_language_translator/domain/repository/feedback_repository.dart'
    as _i976;
import 'package:ai_language_translator/domain/repository/history_repository.dart'
    as _i960;
import 'package:ai_language_translator/domain/repository/offline_package_repository.dart'
    as _i231;
import 'package:ai_language_translator/domain/repository/settings_repository.dart'
    as _i51;
import 'package:ai_language_translator/domain/repository/translation_repository.dart'
    as _i1051;
import 'package:ai_language_translator/local/data_source/history_local_data_source.dart'
    as _i168;
import 'package:ai_language_translator/local/data_source/settings_local_data_source.dart'
    as _i692;
import 'package:ai_language_translator/local/repository_implementation/history_repository_impl.dart'
    as _i653;
import 'package:ai_language_translator/local/repository_implementation/offline_package_repository_impl.dart'
    as _i43;
import 'package:ai_language_translator/local/repository_implementation/settings_repository_impl.dart'
    as _i856;
import 'package:ai_language_translator/network/configuration/dio_configuration.dart'
    as _i855;
import 'package:ai_language_translator/network/data_source/ad_remote_data_source.dart'
    as _i441;
import 'package:ai_language_translator/network/data_source/app_tracking_data_source.dart'
    as _i109;
import 'package:ai_language_translator/network/data_source/auth_data_source.dart'
    as _i467;
import 'package:ai_language_translator/network/data_source/feedback_data_source.dart'
    as _i781;
import 'package:ai_language_translator/network/data_source/translation_data_source.dart'
    as _i1039;
import 'package:ai_language_translator/network/repository_implementation/ad_repository_impl.dart'
    as _i613;
import 'package:ai_language_translator/network/repository_implementation/app_tracking_repository_impl.dart'
    as _i667;
import 'package:ai_language_translator/network/repository_implementation/auth_repository_impl.dart'
    as _i899;
import 'package:ai_language_translator/network/repository_implementation/feedback_repository_impl.dart'
    as _i990;
import 'package:ai_language_translator/network/repository_implementation/translation_repository_impl.dart'
    as _i426;
import 'package:ai_language_translator/presentation/screen/camera/camera_navigator.dart'
    as _i521;
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart'
    as _i542;
import 'package:ai_language_translator/presentation/screen/conversation/conversation_navigator.dart'
    as _i907;
import 'package:ai_language_translator/presentation/screen/conversation_starting/conversation_starting_navigator.dart'
    as _i744;
import 'package:ai_language_translator/presentation/screen/document_preview/document_preview_navigator.dart'
    as _i980;
import 'package:ai_language_translator/presentation/screen/documentation/documentation_navigator.dart'
    as _i590;
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart'
    as _i98;
import 'package:ai_language_translator/presentation/screen/feedback/feedback_navigator.dart'
    as _i625;
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart'
    as _i786;
import 'package:ai_language_translator/presentation/screen/history/history_navigator.dart'
    as _i535;
import 'package:ai_language_translator/presentation/screen/history/view_model/history_view_model.dart'
    as _i735;
import 'package:ai_language_translator/presentation/screen/history_detail/history_detail_navigator.dart'
    as _i605;
import 'package:ai_language_translator/presentation/screen/home/home_navigator.dart'
    as _i145;
import 'package:ai_language_translator/presentation/screen/main/main_navigator.dart'
    as _i932;
import 'package:ai_language_translator/presentation/screen/onboarding/onboarding_navigator.dart'
    as _i67;
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_view_model.dart'
    as _i971;
import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart'
    as _i706;
import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart'
    as _i1000;
import 'package:ai_language_translator/presentation/screen/privacy/privacy_navigator.dart'
    as _i541;
import 'package:ai_language_translator/presentation/screen/report_translation_result/report_translation_result_navigator.dart'
    as _i491;
import 'package:ai_language_translator/presentation/screen/report_translation_result/view_model/report_translation_result_view_model.dart'
    as _i873;
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart'
    as _i69;
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_view_model.dart'
    as _i1042;
import 'package:ai_language_translator/presentation/screen/setting_offline_package/setting_offline_package_navigator.dart'
    as _i445;
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_view_model.dart'
    as _i166;
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/setting_playback_speed_navigator.dart'
    as _i382;
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_view_model.dart'
    as _i230;
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/setting_translation_voice_navigator.dart'
    as _i826;
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_view_model.dart'
    as _i880;
import 'package:ai_language_translator/presentation/screen/splash/splash_navigator.dart'
    as _i809;
import 'package:ai_language_translator/presentation/screen/term/term_navigator.dart'
    as _i170;
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart'
    as _i500;
import 'package:ai_language_translator/presentation/screen/voice/voice_navigator.dart'
    as _i863;
import 'package:ai_language_translator/service/admob/admob_service.dart'
    as _i787;
import 'package:ai_language_translator/service/camera_service/camera_service.dart'
    as _i295;
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart'
    as _i192;
import 'package:ai_language_translator/service/document_service/document_service.dart'
    as _i234;
import 'package:ai_language_translator/service/iap/iap_service.dart' as _i849;
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart'
    as _i568;
import 'package:ai_language_translator/service/notification/fcm_service.dart'
    as _i441;
import 'package:ai_language_translator/service/ocr_service/ocr_service.dart'
    as _i893;
import 'package:ai_language_translator/service/permission/permission_service.dart'
    as _i631;
import 'package:ai_language_translator/service/speech_service/speech_service.dart'
    as _i353;
import 'package:ai_language_translator/service/tts_service/tts_service.dart'
    as _i676;
import 'package:ai_language_translator/utility/enumeration/translation_language.dart'
    as _i687;
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:go_router/go_router.dart' as _i583;
import 'package:injectable/injectable.dart' as _i526;
import 'package:package_info_plus/package_info_plus.dart' as _i655;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final globalDependencyInjectionModule = _$GlobalDependencyInjectionModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => globalDependencyInjectionModule.sharedPreferences,
      preResolve: true,
    );
    await gh.factoryAsync<_i655.PackageInfo>(
      () => globalDependencyInjectionModule.packageInfo,
      preResolve: true,
    );
    gh.factory<_i873.ReportTranslationResultViewModel>(
      () => _i873.ReportTranslationResultViewModel(),
    );
    gh.singleton<_i849.IapService>(() => _i849.IapService());
    gh.lazySingleton<_i461.AppLifecycleObserver>(
      () => _i461.AppLifecycleObserver(),
    );
    gh.lazySingleton<_i787.AdmobService>(
      () => _i787.AdmobService(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i295.CameraService>(() => _i295.CameraService());
    gh.lazySingleton<_i192.ConnectivityService>(
      () => _i192.ConnectivityService(),
    );
    gh.lazySingleton<_i234.DocumentService>(
      () => const _i234.DocumentService(),
    );
    gh.lazySingleton<_i568.MlKitTranslationService>(
      () => _i568.MlKitTranslationService(),
    );
    gh.lazySingleton<_i441.FcmService>(() => _i441.FcmService());
    gh.lazySingleton<_i893.OcrService>(() => _i893.OcrService());
    gh.lazySingleton<_i631.PermissionService>(() => _i631.PermissionService());
    await gh.factoryAsync<String>(
      () => globalDependencyInjectionModule.deviceID,
      instanceName: 'deviceID',
      preResolve: true,
    );
    gh.lazySingleton<_i692.SettingsLocalDataSource>(
      () => _i692.SettingsLocalDataSource(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i231.OfflinePackageRepository>(
      () => _i43.OfflinePackageRepositoryImpl(
        gh<_i568.MlKitTranslationService>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.singleton<_i855.DioConfiguration>(
      () => _i855.DioConfiguration(
        gh<_i460.SharedPreferences>(),
        gh<_i655.PackageInfo>(),
        gh<String>(instanceName: 'deviceID'),
      ),
    );
    gh.lazySingleton<_i353.SpeechService>(
      () => _i353.SpeechService(
        gh<_i192.ConnectivityService>(),
        gh<_i676.TtsService>(),
        gh<_i361.Dio>(instanceName: 'appDio'),
      ),
    );
    gh.lazySingleton<_i51.SettingsRepository>(
      () => _i856.SettingsRepositoryImpl(gh<_i692.SettingsLocalDataSource>()),
    );
    gh.factory<_i1000.PremiumUpgradeViewModel>(
      () => _i1000.PremiumUpgradeViewModel(
        gh<_i849.IapService>(),
        gh<_i51.SettingsRepository>(),
      ),
    );
    gh.singleton<_i361.Dio>(
      () =>
          globalDependencyInjectionModule.hubDio(gh<_i855.DioConfiguration>()),
      instanceName: 'hubDio',
    );
    gh.factory<_i500.VoiceViewModel>(
      () => _i500.VoiceViewModel(gh<_i353.SpeechService>()),
    );
    gh.factory<_i166.SettingOfflinePackageViewModel>(
      () => _i166.SettingOfflinePackageViewModel(
        gh<_i231.OfflinePackageRepository>(),
        gh<_i192.ConnectivityService>(),
      ),
    );
    gh.lazySingleton<_i441.AdRemoteDataSource>(
      () => _i441.AdRemoteDataSource(gh<_i361.Dio>(instanceName: 'hubDio')),
    );
    gh.lazySingleton<_i109.AppTrackingDataSource>(
      () => _i109.AppTrackingDataSource(gh<_i361.Dio>(instanceName: 'hubDio')),
    );
    gh.singleton<_i361.Dio>(
      () =>
          globalDependencyInjectionModule.appDio(gh<_i855.DioConfiguration>()),
      instanceName: 'appDio',
    );
    gh.lazySingleton<_i752.AppTrackingRepository>(
      () => _i667.AppTrackingRepositoryImpl(
        remoteDataSource: gh<_i109.AppTrackingDataSource>(),
      ),
    );
    gh.lazySingleton<_i676.TtsService>(
      () => _i676.TtsService(
        settingsRepository: gh<_i51.SettingsRepository>(),
        connectivityService: gh<_i192.ConnectivityService>(),
      ),
    );
    gh.factoryParam<
      _i1042.SettingViewModel,
      _i687.TranslationLanguage,
      dynamic
    >(
      (targetLanguage, _) => _i1042.SettingViewModel(
        gh<_i676.TtsService>(),
        gh<_i51.SettingsRepository>(),
        gh<_i192.ConnectivityService>(),
        targetLanguage,
      ),
    );
    gh.factory<_i230.SettingPlaybackSpeedViewModel>(
      () => _i230.SettingPlaybackSpeedViewModel(
        gh<_i51.SettingsRepository>(),
        gh<_i676.TtsService>(),
      ),
    );
    gh.lazySingleton<_i467.AuthDataSource>(
      () => _i467.AuthDataSource(gh<_i361.Dio>(instanceName: 'appDio')),
    );
    gh.lazySingleton<_i781.FeedbackDataSource>(
      () => _i781.FeedbackDataSource(gh<_i361.Dio>(instanceName: 'appDio')),
    );
    gh.lazySingleton<_i1039.TranslationDataSource>(
      () => _i1039.TranslationDataSource(gh<_i361.Dio>(instanceName: 'appDio')),
    );
    gh.lazySingleton<_i332.AdRepository>(
      () => _i613.AdRepositoryImpl(
        remoteDataSource: gh<_i441.AdRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i1051.TranslationRepository>(
      () => _i426.TranslationRepositoryImpl(
        gh<_i1039.TranslationDataSource>(),
        gh<_i568.MlKitTranslationService>(),
        gh<_i192.ConnectivityService>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i168.HistoryLocalDataSource>(
      () => _i168.HistoryLocalDataSource(
        gh<_i460.SharedPreferences>(),
        gh<_i361.Dio>(instanceName: 'appDio'),
        gh<_i192.ConnectivityService>(),
      ),
    );
    gh.lazySingleton<_i712.GlobalViewModel>(
      () => _i712.GlobalViewModel(
        gh<_i461.AppLifecycleObserver>(),
        gh<_i192.ConnectivityService>(),
        gh<_i787.AdmobService>(),
        gh<_i441.FcmService>(),
        gh<_i752.AppTrackingRepository>(),
        gh<_i332.AdRepository>(),
        gh<_i51.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i14.AuthRepository>(
      () => _i899.AuthRepositoryImpl(
        gh<_i467.AuthDataSource>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i976.FeedbackRepository>(
      () => _i990.FeedbackRepositoryImpl(gh<_i781.FeedbackDataSource>()),
    );
    gh.factoryParam<
      _i880.SettingTranslationVoiceViewModel,
      _i687.TranslationLanguage?,
      _i687.TranslationLanguage
    >(
      (sourceLanguage, targetLanguage) =>
          _i880.SettingTranslationVoiceViewModel(
            gh<_i676.TtsService>(),
            gh<_i51.SettingsRepository>(),
            gh<_i192.ConnectivityService>(),
            sourceLanguage,
            targetLanguage,
          ),
    );
    gh.lazySingleton<_i960.HistoryRepository>(
      () => _i653.HistoryRepositoryImpl(
        gh<_i168.HistoryLocalDataSource>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.singleton<_i583.GoRouter>(
      () => globalDependencyInjectionModule.router(gh<_i712.GlobalViewModel>()),
    );
    gh.factory<_i542.CameraViewModel>(
      () => _i542.CameraViewModel(
        gh<_i295.CameraService>(),
        gh<_i893.OcrService>(),
        gh<_i1051.TranslationRepository>(),
        gh<_i960.HistoryRepository>(),
      ),
    );
    gh.factory<_i786.FeedbackViewModel>(
      () => _i786.FeedbackViewModel(gh<_i976.FeedbackRepository>()),
    );
    gh.factory<_i971.OnboardingViewModel>(
      () => _i971.OnboardingViewModel(
        gh<_i14.AuthRepository>(),
        gh<String>(instanceName: 'deviceID'),
        gh<_i631.PermissionService>(),
      ),
    );
    gh.factory<_i521.CameraNavigator>(
      () => _i521.CameraNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i907.ConversationNavigator>(
      () => _i907.ConversationNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i744.ConversationStartingNavigator>(
      () => _i744.ConversationStartingNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i980.DocumentPreviewNavigator>(
      () => _i980.DocumentPreviewNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i590.DocumentationNavigator>(
      () => _i590.DocumentationNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i625.FeedbackNavigator>(
      () => _i625.FeedbackNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i535.HistoryNavigator>(
      () => _i535.HistoryNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i605.HistoryDetailNavigator>(
      () => _i605.HistoryDetailNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i145.HomeNavigator>(
      () => _i145.HomeNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i932.MainNavigator>(
      () => _i932.MainNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i67.OnboardingNavigator>(
      () => _i67.OnboardingNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i706.PremiumUpgradeNavigator>(
      () => _i706.PremiumUpgradeNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i541.PrivacyNavigator>(
      () => _i541.PrivacyNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i491.ReportTranslationResultNavigator>(
      () =>
          _i491.ReportTranslationResultNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i69.SettingNavigator>(
      () => _i69.SettingNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i445.SettingOfflinePackageNavigator>(
      () => _i445.SettingOfflinePackageNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i382.SettingPlaybackSpeedNavigator>(
      () => _i382.SettingPlaybackSpeedNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i826.SettingTranslationVoiceNavigator>(
      () =>
          _i826.SettingTranslationVoiceNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i809.SplashNavigator>(
      () => _i809.SplashNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i170.TermNavigator>(
      () => _i170.TermNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.factory<_i863.VoiceNavigator>(
      () => _i863.VoiceNavigator(router: gh<_i583.GoRouter>()),
    );
    gh.lazySingleton<_i735.HistoryViewModel>(
      () => _i735.HistoryViewModel(gh<_i960.HistoryRepository>()),
    );
    gh.lazySingleton<_i1015.TranslationViewModel>(
      () => _i1015.TranslationViewModel(
        gh<_i1051.TranslationRepository>(),
        gh<_i51.SettingsRepository>(),
        gh<_i960.HistoryRepository>(),
        gh<_i676.TtsService>(),
        gh<_i192.ConnectivityService>(),
      ),
    );
    gh.factory<_i98.DocumentationViewModel>(
      () => _i98.DocumentationViewModel(
        gh<_i234.DocumentService>(),
        gh<_i1051.TranslationRepository>(),
        gh<_i960.HistoryRepository>(),
        gh<_i1015.TranslationViewModel>(),
        gh<_i712.GlobalViewModel>(),
      ),
    );
    return this;
  }
}

class _$GlobalDependencyInjectionModule
    extends _i1061.GlobalDependencyInjectionModule {}
