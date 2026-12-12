import 'package:ai_language_translator/domain/model/offline_package.dart';
import 'package:ai_language_translator/domain/repository/offline_package_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_state.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/utility/extension/offline_package.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';

@injectable
class SettingOfflinePackageViewModel
    extends BaseCubit<SettingOfflinePackageState> {
  SettingOfflinePackageViewModel(
    this._offlinePackageRepository,
    this._connectivityService,
  ) : super(
        const SettingOfflinePackageState(
          storageUsed: 0.0,
          storageTotal: 32.0,
          readyPackages: [],
          availablePackages: [],
        ),
      ) {
    loadPackages();
  }

  final OfflinePackageRepository _offlinePackageRepository;
  final ConnectivityService _connectivityService;

  Future<void> loadPackages() async {
    if (isClosed) return;
    if (state.readyPackages.isEmpty && state.availablePackages.isEmpty) {
      emit(state.copyWith(status: .loading));
    }
    final result = await _offlinePackageRepository.getOfflinePackages();
    if (isClosed) return;

    if (result is Success<List<OfflinePackage>>) {
      final packages = result.data;
      final ready = packages.where((p) => p.isReady).toList();
      final available = packages.where((p) => !p.isReady).toList();

      emit(
        state.copyWith(
          status: .success,
          readyPackages: ready,
          availablePackages: available,
          storageUsed: ready.totalStorageUsedGb,
        ),
      );
    } else if (result is Error<List<OfflinePackage>>) {
      emit(
        state.copyWith(
          status: .failure,
          errorMessage: Nullable(result.message ?? result.error.toString()),
        ),
      );
    }
  }

  Future<void> downloadPackage(OfflinePackage package) async {
    if (isClosed || state.downloadingPackageIds.contains(package.id)) return;

    final isOnline = await _connectivityService.isOnline;
    if (!isOnline) {
      emit(state.copyWith(errorMessage: const Nullable('NO_INTERNET')));
      return;
    }

    emit(
      state.copyWith(
        downloadingPackageIds: {...state.downloadingPackageIds, package.id},
        downloadProgress: {...state.downloadProgress, package.id: 0.0},
        errorMessage: const Nullable(null),
      ),
    );
    try {
      final result = await _offlinePackageRepository.downloadPackage(
        package,
        onProgress: (progress) {
          if (isClosed) return;
          emit(
            state.copyWith(
              downloadProgress: {
                ...state.downloadProgress,
                package.id: progress,
              },
            ),
          );
        },
      );
      if (result is Success && !isClosed) {
        final updatedAvailable = state.availablePackages
            .where((p) => p.id != package.id)
            .toList();
        final downloadedPackage = package.copyWith(isReady: true);
        final updatedReady = [...state.readyPackages, downloadedPackage];
        final updatedDownloading = Set<String>.from(state.downloadingPackageIds)
          ..remove(package.id);
        final updatedProgress = Map<String, double>.from(state.downloadProgress)
          ..remove(package.id);

        emit(
          state.copyWith(
            readyPackages: updatedReady,
            availablePackages: updatedAvailable,
            downloadingPackageIds: updatedDownloading,
            downloadProgress: updatedProgress,
            storageUsed: updatedReady.totalStorageUsedGb,
          ),
        );

        await loadPackages();
      } else if (result is Error && !isClosed) {
        final isStillOnline = await _connectivityService.isOnline;
        emit(
          state.copyWith(
            errorMessage: Nullable(
              isStillOnline
                  ? (result.error is FormatException
                        ? (result.error as FormatException).message
                        : 'Could not download this model.')
                  : 'NO_INTERNET',
            ),
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        final isStillOnline = await _connectivityService.isOnline;
        emit(
          state.copyWith(
            errorMessage: Nullable(
              isStillOnline ? e.toString() : 'NO_INTERNET',
            ),
          ),
        );
      }
    } finally {
      if (!isClosed) {
        final updatedDownloading = Set<String>.from(state.downloadingPackageIds)
          ..remove(package.id);
        final updatedProgress = Map<String, double>.from(state.downloadProgress)
          ..remove(package.id);
        emit(
          state.copyWith(
            downloadingPackageIds: updatedDownloading,
            downloadProgress: updatedProgress,
          ),
        );
      }
    }
  }

  void clearErrorMessage() {
    if (!isClosed && state.errorMessage != null) {
      emit(state.copyWith(errorMessage: const Nullable(null)));
    }
  }

  Future<void> deletePackage(OfflinePackage package) async {
    if (isClosed || state.deletingPackageIds.contains(package.id)) return;
    emit(
      state.copyWith(
        deletingPackageIds: {...state.deletingPackageIds, package.id},
      ),
    );
    try {
      final result = await _offlinePackageRepository.deletePackage(package);
      if (result is Success && !isClosed) {
        final updatedReady = state.readyPackages
            .where((p) => p.id != package.id)
            .toList();
        final unreadyPackage = package.copyWith(isReady: false);
        final updatedAvailable = [...state.availablePackages, unreadyPackage];
        final updatedDeleting = Set<String>.from(state.deletingPackageIds)
          ..remove(package.id);

        emit(
          state.copyWith(
            readyPackages: updatedReady,
            availablePackages: updatedAvailable,
            deletingPackageIds: updatedDeleting,
            storageUsed: updatedReady.totalStorageUsedGb,
          ),
        );

        await loadPackages();
      } else if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage: const Nullable('Could not delete this model.'),
          ),
        );
      }
    } finally {
      if (!isClosed) {
        final updatedDeleting = Set<String>.from(state.deletingPackageIds)
          ..remove(package.id);
        emit(state.copyWith(deletingPackageIds: updatedDeleting));
      }
    }
  }
}
