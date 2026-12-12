import 'dart:async';

import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/repository/history_repository.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_control_footer.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/conversation_messages_list.dart';
import 'package:ai_language_translator/presentation/screen/conversation_starting/widget/message_bubble.dart';
import 'package:ai_language_translator/service/speech_service/speech_service.dart';
import 'package:ai_language_translator/utility/enumeration/translation_language.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get_it/get_it.dart';

class ConversationStartingViewContent extends StatefulWidget {
  const ConversationStartingViewContent({super.key});

  @override
  State<ConversationStartingViewContent> createState() =>
      _ConversationStartingViewContentState();
}

class _ConversationStartingViewContentState
    extends State<ConversationStartingViewContent> {
  final _speech = GetIt.I<SpeechService>();
  final _messages =
      <({bool left, String original, TranslationResult translation})>[];
  late final TranslationLanguage _left;
  late final TranslationLanguage _right;
  late final AppLifecycleListener _lifecycle;
  bool _activeLeft = true;
  SpeechPhase? _phase;
  bool get _listening => _phase != null;
  bool _translating = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    final languages = context.read<TranslationViewModel>().state;
    _right = languages.targetLanguage;
    _left =
        languages.sourceLanguage ??
        (_right == .english ? .vietnamese : .english);
    _lifecycle = AppLifecycleListener(onHide: _cancelRecording);
  }

  void _cancelRecording() {
    if (_listening) _speech.cancel();
  }

  @override
  void dispose() {
    _cancelRecording();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _start(bool left) async {
    if (_listening || _translating) return;
    final source = left ? _left : _right;
    final target = left ? _right : _left;
    setState(() {
      _activeLeft = left;
      _phase = .preparing;
      _message = null;
    });
    try {
      final transcript = await _speech.capture(
        language: source,
        stopAfterSilence: true,
        onPhase: (phase) {
          if (mounted) setState(() => _phase = phase);
        },
      );
      if (!mounted || transcript == null) return;
      final text = transcript.text;
      if (text.isEmpty) {
        setState(() => _message = 'No speech was detected. Try again.');
        return;
      }
      setState(() => _phase = null);
      setState(() => _translating = true);
      final result = await GetIt.I<TranslationRepository>().translateText(
        text: text,
        sourceLanguage: source.code,
        targetLanguage: target.code,
        offlineOnly: transcript.offline,
      );
      if (!mounted) return;
      switch (result) {
        case Success(data: final translation):
          setState(
            () => _messages.add((
              left: left,
              original: text,
              translation: translation,
            )),
          );
          unawaited(
            GetIt.I<HistoryRepository>().recordTranslation(
              source: source.code,
              target: target.code,
              original: text,
              translated: translation.translatedText,
              onDevice: translation.onDevice,
            ),
          );
        case Error(message: final message):
          setState(
            () => _message = message ?? 'Could not translate this turn.',
          );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = error is StateError
              ? error.message
              : 'Speech recognition is unavailable.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _phase = null;
          _translating = false;
        });
      }
    }
  }

  void _stopTurn() {
    if (_phase == .processing) {
      _speech.cancel();
    } else {
      _speech.finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Padding(
        padding: context.edgeInsets(top: 24),
        child: Column(
          children: [
            ConversationMessagesList(
              isListening: _phase == .recording,
              messages: [
                for (final entry in _messages)
                  MessageBubble(
                    speaker: entry.left ? .speakerLeft : .speakerRight,
                    originalText: entry.original,
                    translatedText: entry.translation.translatedText,
                    targetLanguage: entry.left ? _right : _left,
                    onDevice: entry.translation.onDevice,
                  ),
              ],
            ),
            if (_translating) const LinearProgressIndicator(),
            if (_phase == .processing) const Text('Transcribing recording…'),
            if (_message case final message?)
              Padding(padding: const EdgeInsets.all(12), child: Text(message)),
            ConversationControlFooter(
              leftLanguage: _left.displayName,
              rightLanguage: _right.displayName,
              onLeft: _listening || _translating ? null : () => _start(true),
              onRight: _listening || _translating ? null : () => _start(false),
              active: _listening,
              onPause: _listening ? _stopTurn : null,
              onMic: _translating
                  ? null
                  : () => _listening ? _stopTurn() : _start(_activeLeft),
            ),
          ],
        ),
      ),
    );
  }
}
