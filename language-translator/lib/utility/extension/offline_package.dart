import 'package:ai_language_translator/domain/model/offline_package.dart';

extension OfflinePackageExtension on OfflinePackage {
  double get sizeInMb {
    return double.tryParse(size.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 30.0;
  }
}

extension OfflinePackageListExtension on Iterable<OfflinePackage> {
  double get totalStorageUsedGb {
    var totalMb = 0.0;
    for (final pkg in this) {
      totalMb += pkg.sizeInMb;
    }
    return double.parse((totalMb / 1024.0).toStringAsFixed(2));
  }
}
