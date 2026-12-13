import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/domain/repository/history_repository.dart';
import 'package:ai_language_translator/local/data_source/history_local_data_source.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

@LazySingleton(as: HistoryRepository)
class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._localDataSource, this._preferences);

  final SharedPreferences _preferences;

  final HistoryLocalDataSource _localDataSource;

  @override
  Future<void> recordTranslation({
    required String source,
    required String target,
    required String original,
    required String translated,
    bool onDevice = false,
  }) async {
    if (_preferences.getBool('history_auto_save') == false ||
        original.trim().isEmpty ||
        translated.trim().isEmpty) {
      return;
    }
    await saveHistoryItem(
      HistoryItemModel(
        id: const Uuid().v4(),
        sourceLanguage: source,
        targetLanguage: target,
        sourceText: original,
        targetText: translated,
        onDevice: onDevice,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  Stream<void> get historyStream => _localDataSource.historyStream;

  @override
  Future<Result<List<HistoryItemModel>>> getHistoryItems() async {
    try {
      final items = _localDataSource.getHistoryList();
      return .success(items);
    } catch (e) {
      return .error(Exception('Failed to get history items: $e'));
    }
  }

  @override
  Future<Result<void>> saveHistoryItem(HistoryItemModel item) async {
    try {
      await _localDataSource.saveHistoryItem(item);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to save history item: $e'));
    }
  }

  @override
  Future<Result<void>> deleteHistoryItem(String id) async {
    try {
      await _localDataSource.deleteHistoryItem(id);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to delete history item: $e'));
    }
  }

  @override
  Future<Result<void>> togglePin(String id) async {
    try {
      await _localDataSource.togglePin(id);
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to toggle pin on history item: $e'));
    }
  }

  @override
  Future<Result<void>> clearHistory() async {
    try {
      await _localDataSource.clearHistory();
      return const .success(null);
    } catch (e) {
      return .error(Exception('Failed to clear history: $e'));
    }
  }
}
