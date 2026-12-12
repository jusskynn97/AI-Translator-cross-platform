import 'dart:async';
import 'dart:io';

import 'package:ai_language_translator/service/speech_service/offline_speech_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineSpeechModels extends StatefulWidget {
  const OfflineSpeechModels({super.key});

  @override
  State<OfflineSpeechModels> createState() => _OfflineSpeechModelsState();
}

class _OfflineSpeechModelsState extends State<OfflineSpeechModels> {
  final _model = OfflineSpeechModel.instance;
  bool? _installed;
  bool _changing = false;

  @override
  void initState() {
    super.initState();
    _model.progress.addListener(_onProgress);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _model.progress.removeListener(_onProgress);
    super.dispose();
  }

  void _onProgress() {
    if (_model.progress.value == null) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    try {
      final ready = await _model.isInstalled();
      if (mounted) setState(() => _installed = ready);
    } on FileSystemException {
      if (mounted) setState(() => _installed = false);
    }
  }

  Future<void> _change({required bool remove}) async {
    if (_changing) return;
    setState(() => _changing = true);
    try {
      if (remove) {
        await _model.remove();
      } else {
        final wifiOnly =
            GetIt.I<SharedPreferences>().getBool('download_wifi_only') ?? true;
        if (wifiOnly &&
            !(await Connectivity().checkConnectivity()).contains(
              ConnectivityResult.wifi,
            )) {
          _show('Connect to Wi-Fi to download the speech model.');
          return;
        }
        await _model.download();
      }
    } on DioException catch (error) {
      if (!CancelToken.isCancel(error)) {
        _show(
          'Could not download the speech model. Check your connection and try again.',
        );
      }
    } catch (_) {
      _show(
        remove
            ? 'Could not remove the speech model.'
            : 'Could not install the speech model. Check available storage and try again.',
      );
    } finally {
      await _refresh();
      if (mounted) setState(() => _changing = false);
    }
  }

  void _show(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Platform.isAndroid && !Platform.isIOS) return const SizedBox.shrink();
    return ValueListenableBuilder<double?>(
      valueListenable: _model.progress,
      builder: (context, progress, _) {
        final installed = _installed == true;
        final size = (OfflineSpeechModel.totalBytes / 1000000).round();
        return Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Offline speech'),
                subtitle: Text(
                  installed
                      ? 'Installed • $size MB\nUsed by Voice and Conversation. Also install the translation packs for your languages.'
                      : 'Whisper multilingual • $size MB\nDownload once to recognize speech on your device.',
                ),
                trailing: progress != null || _changing || _installed == null
                    ? null
                    : IconButton(
                        tooltip: installed
                            ? 'Remove offline speech model'
                            : 'Download offline speech model',
                        onPressed: () => _change(remove: installed),
                        icon: Icon(
                          installed ? Icons.delete_outline : Icons.download,
                        ),
                      ),
              ),
              if (progress != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                  child: Row(
                    children: [
                      Expanded(child: LinearProgressIndicator(value: progress)),
                      TextButton(
                        onPressed: _model.cancelDownload,
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              if (progress == null && (_changing || _installed == null))
                const LinearProgressIndicator(),
            ],
          ),
        );
      },
    );
  }
}
