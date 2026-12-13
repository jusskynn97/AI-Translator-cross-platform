import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/local/utility/constant/share_preference_key.dart';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/network/utility/constant/network_constant.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

@lazySingleton
class HistoryLocalDataSource with WidgetsBindingObserver {
  HistoryLocalDataSource(
    this._preferences,
    @Named('appDio') this._dio,
    ConnectivityService connectivity,
  ) {
    WidgetsBinding.instance.addObserver(this);
    connectivity.onStatusChanged.listen((online) {
      if (online) unawaited(sync());
    });
    unawaited(sync());
  }

  final SharedPreferences _preferences;
  final Dio _dio;
  final _changes = StreamController<void>.broadcast();
  Future<void> _writes = Future.value();
  bool _syncing = false;
  bool _restoring = false;
  static const _stateKey = 'translation_history_v2';
  static final _validCode = RegExp(r'^[A-Za-z0-9_-]{43}$');
  Stream<void> get historyStream => _changes.stream;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed) unawaited(sync());
  }

  Future<File> _codeFile() async => File(
    '${(await getApplicationSupportDirectory()).path}/guest_recovery_v1',
  );

  late Future<String> _recoveryCode = _loadCode();

  Future<String> _loadCode() async {
    final file = await _codeFile();
    if (await file.exists()) {
      final code = (await file.readAsString()).trim();
      if (_validCode.hasMatch(code)) return code;
    }
    final random = Random.secure();
    final code = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
    await _writeCode(file, code);
    return code;
  }

  Future<void> _writeCode(File file, String code) async {
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(code, flush: true);
    await temp.rename(file.path);
  }

  Future<String> get recoveryCode => _recoveryCode;

  Future<void> restore(String input) async {
    final code = input.trim();
    if (!_validCode.hasMatch(code)) {
      throw const FormatException('Invalid recovery code.');
    }
    if (_syncing || _restoring) {
      throw StateError('History sync is in progress. Try again.');
    }
    _restoring = true;
    try {
      await _writes;
      if (getHistoryList().isNotEmpty || _pending().isNotEmpty) {
        throw StateError(
          'Restore requires an empty local history with no pending changes.',
        );
      }
      final remote = await _request(code, [], restore: true);
      await _recoveryCode;
      await _writeCode(await _codeFile(), code);
      _recoveryCode = Future.value(code);
      await _persist(remote, []);
    } finally {
      _restoring = false;
    }
  }

  Map<String, dynamic>? _readState() {
    final value = _preferences.getString(_stateKey);
    if (value == null) return null;
    return Map<String, dynamic>.from(jsonDecode(value) as Map);
  }

  List<HistoryItemModel> getHistoryList() {
    final stored =
        _readState()?['items'] ??
        jsonDecode(
          _preferences.getString(SharedPreferenceKey.translationHistory) ??
              '[]',
        );
    return _decodeItems(stored);
  }

  List<HistoryItemModel> _decodeItems(Object? input) => (input as List)
      .map(
        (item) =>
            HistoryItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
      )
      .toList();

  List<Map<String, dynamic>> _pending() =>
      (_readState()?['pending'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

  Future<void> _persist(
    List<HistoryItemModel> items,
    List<Map<String, dynamic>> pending,
  ) async {
    final saved = await _preferences.setString(
      _stateKey,
      jsonEncode({'items': items, 'pending': pending}),
    );
    if (!saved) throw StateError('Could not save history.');
    _changes.add(null);
  }

  Future<void> _enqueue(Future<void> Function() write) {
    final result = _writes.then((_) => write());
    _writes = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  List<HistoryItemModel> _apply(
    List<HistoryItemModel> items,
    Map<String, dynamic> op,
  ) {
    final id = op['id'];
    return switch (op['type']) {
      'clear' => [],
      'delete' => items.where((item) => item.id != id).toList(),
      'pin' => [
        for (final item in items)
          item.id == id ? item.copyWith(isPinned: op['pinned'] as bool) : item,
      ],
      _ => [
        HistoryItemModel.fromJson(Map<String, dynamic>.from(op['item'] as Map)),
        ...items.where((item) => item.id != id).take(199),
      ],
    };
  }

  Future<void> _change(
    Map<String, dynamic> Function(List<HistoryItemModel>) build,
  ) async {
    if (_restoring) throw StateError('History restore is in progress.');
    await _enqueue(() async {
      final items = getHistoryList();
      final op = {...build(items), 'operation_id': const Uuid().v4()};
      await _persist(_apply(items, op), [..._pending(), op]);
    });
    unawaited(sync());
  }

  Future<void> saveHistoryItem(HistoryItemModel item) =>
      _change((_) => {'type': 'save', 'id': item.id, 'item': item.toJson()});
  Future<void> deleteHistoryItem(String id) =>
      _change((_) => {'type': 'delete', 'id': id});
  Future<void> togglePin(String id) => _change(
    (items) => {
      'type': 'pin',
      'id': id,
      'pinned':
          !(items.where((item) => item.id == id).firstOrNull?.isPinned ??
              false),
    },
  );
  Future<void> clearHistory() => _change((_) => {'type': 'clear'});

  Future<List<HistoryItemModel>> _request(
    String code,
    List<Map<String, dynamic>> operations, {
    bool restore = false,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/history/sync/',
      data: {'operations': operations, 'restore': restore},
      options: Options(
        headers: {'X-History-Recovery': code},
        extra: {NetworkConstant.skipEnvelope: true},
      ),
    );
    return _decodeItems(response.data!['items']);
  }

  Future<void> sync() async {
    if (_syncing || _restoring || NetworkConfiguration.apiUrl.isEmpty) return;
    _syncing = true;
    try {
      final code = await _recoveryCode;
      await _enqueue(() async {
        if (_readState() != null) return;
        final previous = getHistoryList();
        if (previous.isEmpty) return;
        final items = previous
            .map(
              (item) =>
                  item.copyWith(createdAt: item.createdAt ?? DateTime.now()),
            )
            .toList();
        await _persist(items, [
          for (final item in items)
            {
              'type': 'save',
              'id': item.id,
              'item': item.toJson(),
              'operation_id': const Uuid().v4(),
            },
        ]);
      });
      while (true) {
        await _writes;
        final pending = _pending();
        if (pending.isEmpty) {
          final remote = await _request(code, []);
          var changed = false;
          await _enqueue(() async {
            changed = _pending().isNotEmpty;
            if (!changed &&
                jsonEncode(remote) != jsonEncode(getHistoryList())) {
              await _persist(remote, []);
            }
          });
          if (!changed) break;
        } else {
          final batch = pending.take(3).toList();
          await _request(code, batch);
          await _enqueue(
            () => _persist(
              getHistoryList(),
              _pending().skip(batch.length).toList(),
            ),
          );
        }
      }
    } catch (_) {
      // Locally committed operations remain queued for the next connection or resume.
    } finally {
      _syncing = false;
    }
  }
}
