import 'dart:async';

import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/domain/repository/history_repository.dart';
import 'package:ai_language_translator/domain/repository/translation_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_state.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@injectable
class DocumentationViewModel extends BaseCubit<DocumentationState> {
  DocumentationViewModel(
    this._documentService,
    this._translations,
    this._history,
    this._languages,
    this._global,
  ) : super(const DocumentationState());

  final DocumentService _documentService;
  final TranslationRepository _translations;
  final HistoryRepository _history;
  final TranslationViewModel _languages;
  final GlobalViewModel _global;
  int _revision = 0;

  void setActionStatus(ActionStatus actionStatus) =>
      emit(state.copyWith(actionStatus: actionStatus));

  void setSelectedFile(DocumentFile? file) {
    _revision++;
    emit(DocumentationState(selectedFile: file));
  }

  Future<DocumentFile?> pickDocument() async {
    final pickedFile = await _documentService.pickDocument();
    if (pickedFile != null && !isClosed) setSelectedFile(pickedFile);
    return pickedFile;
  }

  void resetState() {
    _revision++;
    emit(const DocumentationState());
  }

  Future<void> analyzingDocument([DocumentFile? file]) async {
    final selected = file ?? state.selectedFile;
    if (selected == null) return;
    final revision = ++_revision;
    final languages = _languages.state;
    emit(DocumentationState(selectedFile: selected, actionStatus: .loading));
    try {
      if (!_global.isPro) {
        throw StateError('Enable Premium demo to translate documents.');
      }
      var source = languages.sourceLanguage?.code;
      final target = languages.targetLanguage.code;
      if ((selected.isPdf || selected.isDocx) && await _translations.isOnline) {
        if (isClosed || revision != _revision) return;
        emit(state.copyWith(progress: 0.1));
        final result = await _translations.translateDocumentFile(
          file: selected,
          sourceLanguage: source,
          targetLanguage: target,
        );
        if (isClosed || revision != _revision) return;
        switch (result) {
          case Success(data: final bundle):
            final output = await _documentService.saveTranslatedBundle(
              sourceFile: selected,
              bundleBytes: bundle,
            );
            if (isClosed || revision != _revision) return;
            if (!_global.isPro) {
              throw StateError('Enable Premium demo to translate documents.');
            }
            emit(
              state.copyWith(
                actionStatus: .success,
                translatedText: output.translatedText,
                targetCode: target,
                onDevice: false,
                progress: 1,
                translatedFile: Nullable(output.file),
              ),
            );
            unawaited(
              _history.recordTranslation(
                source: output.sourceLanguage,
                target: output.targetLanguage,
                original: output.sourceText,
                translated: output.translatedText,
              ),
            );
          case Error(message: final message):
            throw StateError(
              message ??
                  'Could not translate this document. Check the language and connection.',
            );
        }
        return;
      }

      final text = await _documentService.extractText(selected.path);
      if (text.isEmpty) {
        throw StateError('This file has no selectable text to translate.');
      }
      if (text.length > 50000) {
        throw StateError('This document contains over 50,000 characters.');
      }
      final chunks = _split(text).toList();
      final translated = <String>[];
      var onDevice = false;
      for (final chunk in chunks) {
        if (isClosed || revision != _revision) return;
        if (!_global.isPro) {
          throw StateError('Enable Premium demo to translate documents.');
        }
        final result = await _translations.translateText(
          text: chunk,
          sourceLanguage: source,
          targetLanguage: target,
        );
        if (isClosed || revision != _revision) return;
        switch (result) {
          case Success(data: final value):
            source ??= value.sourceLanguage;
            onDevice = onDevice || value.onDevice;
            translated.add(value.translatedText);
            emit(state.copyWith(progress: translated.length / chunks.length));
          case Error(message: final message):
            throw StateError(
              message ??
                  'Could not translate this document. Check the language and connection.',
            );
        }
      }
      if (!_global.isPro) {
        throw StateError('Enable Premium demo to translate documents.');
      }
      final output = translated.join('\n\n');
      emit(
        state.copyWith(
          actionStatus: .success,
          translatedText: output,
          targetCode: target,
          onDevice: onDevice,
        ),
      );
      unawaited(
        _history.recordTranslation(
          source: source!,
          target: target,
          original: text,
          translated: output,
          onDevice: onDevice,
        ),
      );
    } catch (error) {
      if (isClosed || revision != _revision) return;
      final message = switch (error) {
        StateError(:final message) => message,
        FormatException(:final message) => message,
        FileSizeLimitExceededException(:final message) =>
          message ?? 'The translated document is too large to preview.',
        PlatformException(:final message) =>
          message ?? 'Could not read the PDF.',
        _ => 'Could not read this file. Check that it is accessible and valid.',
      };
      emit(
        state.copyWith(actionStatus: .failure, errorMessage: Nullable(message)),
      );
    }
  }

  Iterable<String> _split(String text) sync* {
    {
      var remaining = text.trim();
      while (remaining.length > 1800) {
        final space = remaining.lastIndexOf(RegExp(r'\s'), 1800);
        var boundary = space >= 900 ? space : 1800;
        if (remaining.codeUnitAt(boundary - 1) >= 0xD800 &&
            remaining.codeUnitAt(boundary - 1) <= 0xDBFF) {
          boundary--;
        }
        yield remaining.substring(0, boundary);
        remaining = remaining.substring(boundary).trimLeft();
      }
      if (remaining.isNotEmpty) yield remaining;
    }
  }
}
