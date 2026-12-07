import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/domain/repository/ad_repository.dart';
import 'package:ai_language_translator/network/data_source/ad_remote_data_source.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

@LazySingleton(as: AdRepository)
class AdRepositoryImpl implements AdRepository {
  const AdRepositoryImpl({required AdRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final AdRemoteDataSource _remoteDataSource;

  @override
  Future<Result<Advertisement>> getCrossPromotionAd() async {
    try {
      final ad = await _remoteDataSource.getCrossPromotionAd();
      return Result.success(ad);
    } catch (error) {
      return Result.error(error);
    }
  }

  @override
  Future<Result<void>> sendAdEvent({
    required String targetAppId,
    required AdEvent event,
  }) async {
    try {
      await _remoteDataSource.sendAdsEvent({
        'promoted_app_ids': targetAppId,
        'event': event.name,
      });
      return const Result.success(null);
    } catch (error) {
      return Result.error(error);
    }
  }
}
