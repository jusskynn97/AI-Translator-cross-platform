import 'package:ai_language_translator/network/dto/response/auth_response_dto.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract interface class AuthRepository {
  Future<Result<AuthResponseDto>> authenticate({
    required String deviceId,
    required String platform,
  });
}
