import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/utility/helper/result.dart';

abstract class OfflinePackageRepository {
  Future<Result<List<OfflinePackage>>> getOfflinePackages();

  Future<Result<void>> downloadPackage(
    OfflinePackage package, {
    void Function(double progress)? onProgress,
  });

  Future<Result<void>> deletePackage(OfflinePackage package);
}
