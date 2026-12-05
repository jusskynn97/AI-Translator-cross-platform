import 'package:ai_language_translator/domain/repository/app_tracking_repository.dart';
import 'package:ai_language_translator/network/data_source/app_tracking_data_source.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppTrackingRepository)
class AppTrackingRepositoryImpl implements AppTrackingRepository {
  const AppTrackingRepositoryImpl({
    required AppTrackingDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final AppTrackingDataSource _remoteDataSource;

  @override
  Future<Result<void>> sendInstallEvent({String? fcmToken}) async {
    try {
      await _remoteDataSource.trackInstall({'fcm_token': fcmToken});
      return const Result.success(null);
    } catch (error) {
      return Result.error(error);
    }
  }
}
