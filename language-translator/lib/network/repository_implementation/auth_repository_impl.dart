import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_language_translator/domain/repository/auth_repository.dart';
import 'package:ai_language_translator/network/data_source/auth_data_source.dart';
import 'package:ai_language_translator/network/dto/request/auth_request_dto.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._authDataSource, this._sharedPreferences);

  final AuthDataSource _authDataSource;
  final SharedPreferences _sharedPreferences;

  @override
  Future<Result<AuthResponseDto>> authenticate({
    required String deviceId,
    required String platform,
  }) async {
    try {
      final response = await _authDataSource.authenticate(
        request: AuthRequestDto(deviceId: deviceId, platform: platform),
      );
      final authentication = response.toDomain();
      await Future.wait([
        _sharedPreferences.setString(
          NetworkConstant.accessTokenKey,
          authentication.accessToken,
        ),
        _sharedPreferences.setString(
          NetworkConstant.refreshTokenKey,
          authentication.refreshToken,
        ),
      ]);
      return .success(authentication);
    } catch (e) {
      return .error(e);
    }
  }
}
