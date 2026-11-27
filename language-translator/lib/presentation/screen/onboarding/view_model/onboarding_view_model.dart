import 'dart:io' show Platform;
import 'package:ai_language_translator/domain/repository/auth_repository.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/onboarding/view_model/onboarding_state.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:injectable/injectable.dart';

@injectable
class OnboardingViewModel extends BaseCubit<OnboardingState> {
  OnboardingViewModel(this._authRepository, @Named('deviceID') this._deviceId)
    : super(const OnboardingState()) {
    authenticate();
  }

  final AuthRepository _authRepository;
  final String _deviceId;

  /// Calls post authToken API and retries 1 time if it fails.
  Future<void> authenticate({bool isRetry = false}) async {
    final platform = Platform.isIOS
        ? NetworkConstant.platformIOS
        : (Platform.isAndroid
              ? NetworkConstant.platformAndroid
              : Platform.operatingSystem);

    await handleCallData(
      apiCall: _authRepository.authenticate(
        deviceId: _deviceId,
        platform: platform,
      ),
      showLoading: false,
      onSuccess: (authentication) {
        emit(
          state.copyWith(
            status: .success,
            authentication: Nullable(authentication),
            errorMessage: const Nullable(null),
          ),
        );
      },
      onError: (error, errorMessage, errorDetail) {
        if (!isRetry) {
          authenticate(isRetry: true);
        } else {
          emitError(errorMessage ?? error.toString());
        }
      },
    );
  }
}
