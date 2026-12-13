import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';

final class SettingOfflinePackageState extends BaseState {
  const SettingOfflinePackageState({
    super.status,
    super.errorMessage,
    required this.storageUsed,
    required this.storageTotal,
    required this.readyPackages,
    required this.availablePackages,
    this.downloadingPackageIds = const {},
    this.downloadProgress = const {},
    this.deletingPackageIds = const {},
  });

  final double storageUsed;
  final double storageTotal;
  final List<OfflinePackage> readyPackages;
  final List<OfflinePackage> availablePackages;
  final Set<String> downloadingPackageIds;
  final Map<String, double> downloadProgress;
  final Set<String> deletingPackageIds;

  @override
  SettingOfflinePackageState copyWith({
    ViewStatus? status,
    Nullable<String>? errorMessage,
    double? storageUsed,
    double? storageTotal,
    List<OfflinePackage>? readyPackages,
    List<OfflinePackage>? availablePackages,
    Set<String>? downloadingPackageIds,
    Map<String, double>? downloadProgress,
    Set<String>? deletingPackageIds,
  }) {
    return SettingOfflinePackageState(
      status: status ?? this.status,
      errorMessage: errorMessage == null
          ? this.errorMessage
          : errorMessage.value,
      storageUsed: storageUsed ?? this.storageUsed,
      storageTotal: storageTotal ?? this.storageTotal,
      readyPackages: readyPackages ?? this.readyPackages,
      availablePackages: availablePackages ?? this.availablePackages,
      downloadingPackageIds:
          downloadingPackageIds ?? this.downloadingPackageIds,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      deletingPackageIds: deletingPackageIds ?? this.deletingPackageIds,
    );
  }
}
