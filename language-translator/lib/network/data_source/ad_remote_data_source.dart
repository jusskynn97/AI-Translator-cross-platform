import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/network/configuration/retrofit_annotation.dart';
import 'package:ai_language_translator/network/dto/response/ad_config_response_dto.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';

part 'ad_remote_data_source.g.dart';

@lazySingleton
@RestApi()
abstract class AdRemoteDataSource {
  @factoryMethod
  factory AdRemoteDataSource(@Named('hubDio') Dio dio) = _AdRemoteDataSource;

  @InjectHubQuery
  @GET(HubEndpoint.frequency)
  Future<AdConfigDto> getFullscreenAdFrequency();

  @InjectHubQuery
  @GET(HubEndpoint.ads)
  Future<Advertisement> getCrossPromotionAd();

  @InjectHubBodyHostAppId
  @POST(HubEndpoint.adsEvent)
  Future<void> sendAdsEvent(@Body() Map<String, dynamic> requestBody);
}
