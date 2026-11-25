import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_state.dart';
import 'package:ai_language_translator/utility/constant/offline_package_constant.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';

@injectable
class SettingOfflinePackageViewModel
    extends BaseCubit<SettingOfflinePackageState> {
  SettingOfflinePackageViewModel()
    : super(
        // TODO: Remove mock data
        const SettingOfflinePackageState(
          storageUsed: 1.2,
          storageTotal: 32,
          readyPackages: OfflinePackageConstant.readyPackages,
          availablePackages: OfflinePackageConstant.availablePackages,
        ),
      );

  void deletePackage(OfflinePackage package) {
    // Remove the package from readyPackages and add it back to availablePackages
    final newReady = List<OfflinePackage>.from(state.readyPackages)
      ..removeWhere((p) => p.id == package.id);
    final newAvailable = [
      ...state.availablePackages,
      OfflinePackage(
        id: package.id,
        name: package.name,
        type: package.type,
        size: package.size,
        isReady: false,
      ),
    ];
    emit(
      state.copyWith(readyPackages: newReady, availablePackages: newAvailable),
    );
  }

  void downloadPackage(OfflinePackage package) {
    // Remove the package from availablePackages and add it to readyPackages
    final newAvailable = List<OfflinePackage>.from(state.availablePackages)
      ..removeWhere((p) => p.id == package.id);
    final newReady = [
      ...state.readyPackages,
      OfflinePackage(
        id: package.id,
        name: package.name,
        type: package.type,
        size: package.size,
        isReady: true,
      ),
    ];
    emit(
      state.copyWith(readyPackages: newReady, availablePackages: newAvailable),
    );
  }
}
