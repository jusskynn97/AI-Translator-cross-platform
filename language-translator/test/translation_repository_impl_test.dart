import 'dart:io';

import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/domain/model/ocr_translation_result.dart';
import 'package:ai_language_translator/network/data_source/translation_data_source.dart';
import 'package:ai_language_translator/network/dto/request/ocr_block_request_dto.dart';
import 'package:ai_language_translator/network/dto/request/ocr_translation_request_dto.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/network/repository_implementation/translation_repository_impl.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  test(
    'uses the API when online without invoking on-device translation',
    () async {
      final dataSource = _FakeTranslationDataSource();
      final mlKit = _FakeMlKitTranslationService();
      final repository = _repository(
        dataSource: dataSource,
        mlKit: mlKit,
        isOnline: true,
        preferences: preferences,
      );

      final result = await repository.translateText(
        text: 'Hello',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      expect(result, isA<Success<TranslationResult>>());
      expect(dataSource.requests, hasLength(1));
      expect(mlKit.translationCalls, 0);
    },
  );

  test(
    'returns an API connection error instead of falling back offline',
    () async {
      final dataSource = _FakeTranslationDataSource(
        error: DioException(
          requestOptions: RequestOptions(path: '/translations/text/'),
          type: DioExceptionType.connectionError,
        ),
      );
      final mlKit = _FakeMlKitTranslationService();
      final repository = _repository(
        dataSource: dataSource,
        mlKit: mlKit,
        isOnline: true,
        preferences: preferences,
      );

      final result = await repository.translateText(
        text: 'Hello',
        sourceLanguage: 'en',
        targetLanguage: 'vi',
      );

      expect(result, isA<Error<TranslationResult>>());
      expect(dataSource.requests, hasLength(1));
      expect(mlKit.translationCalls, 0);
    },
  );

  test('uses on-device translation when offline', () async {
    final dataSource = _FakeTranslationDataSource();
    final mlKit = _FakeMlKitTranslationService();
    final repository = _repository(
      dataSource: dataSource,
      mlKit: mlKit,
      isOnline: false,
      preferences: preferences,
    );

    final result = await repository.translateText(
      text: 'Hello',
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    );

    expect(result, isA<Success<TranslationResult>>());
    expect(dataSource.requests, isEmpty);
    expect(mlKit.translationCalls, 1);
    expect((result as Success<TranslationResult>).data.onDevice, isTrue);
  });

  test('translates all OCR blocks with one online batch request', () async {
    final dataSource = _FakeTranslationDataSource();
    final repository = _repository(
      dataSource: dataSource,
      mlKit: _FakeMlKitTranslationService(),
      isOnline: true,
      preferences: preferences,
    );
    final blocks = [_ocrBlock('0', 'Hello'), _ocrBlock('1', 'Good morning')];

    final result = await repository.translateOcrBlocks(
      blocks: blocks,
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    );

    expect(result, isA<Success<OcrTranslationResult>>());
    expect(dataSource.ocrRequests, hasLength(1));
    expect(dataSource.ocrRequests.single.blocks, blocks);
    expect(
      dataSource.ocrOptions.single.receiveTimeout,
      const Duration(minutes: 3),
    );
    expect(dataSource.requests, isEmpty);
    expect(
      (result as Success<OcrTranslationResult>).data.blocks.map(
        (block) => block.id,
      ),
      ['0', '1'],
    );
  });

  test('keeps OCR translation on-device when offline', () async {
    final dataSource = _FakeTranslationDataSource();
    final mlKit = _FakeMlKitTranslationService();
    final repository = _repository(
      dataSource: dataSource,
      mlKit: mlKit,
      isOnline: false,
      preferences: preferences,
    );

    final result = await repository.translateOcrBlocks(
      blocks: [_ocrBlock('0', 'Hello'), _ocrBlock('1', 'World')],
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    );

    expect(result, isA<Success<OcrTranslationResult>>());
    expect(dataSource.ocrRequests, isEmpty);
    expect(mlKit.batchTranslationCalls, 1);
    expect(mlKit.translationCalls, 0);
    expect((result as Success<OcrTranslationResult>).data.provider, 'mlkit');
  });

  test('uploads a document to the online translation endpoint', () async {
    final directory = await Directory.systemTemp.createTemp(
      'document-upload-test',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}${Platform.pathSeparator}sample.pdf');
    await file.writeAsBytes([1, 2, 3]);
    final dataSource = _FakeTranslationDataSource();
    final repository = _repository(
      dataSource: dataSource,
      mlKit: _FakeMlKitTranslationService(),
      isOnline: true,
      preferences: preferences,
    );

    final result = await repository.translateDocumentFile(
      file: DocumentFile(
        name: 'sample.pdf',
        path: file.path,
        sizeInBytes: 3,
        extension: 'pdf',
      ),
      sourceLanguage: 'en',
      targetLanguage: 'vi',
    );

    expect(result, isA<Success<List<int>>>());
    expect((result as Success<List<int>>).data, [1, 2, 3]);
    expect(dataSource.documentRequests, 1);
    expect(dataSource.documentSourceLanguage, 'en');
    expect(dataSource.documentTargetLanguage, 'vi');
    expect(dataSource.documentOptions?.responseType, ResponseType.bytes);
  });
}

OcrBlockRequestDto _ocrBlock(String id, String text) => OcrBlockRequestDto(
  id: id,
  text: text,
  bbox: {'left': 0, 'top': 0, 'right': 10, 'bottom': 10},
);

TranslationRepositoryImpl _repository({
  required _FakeTranslationDataSource dataSource,
  required _FakeMlKitTranslationService mlKit,
  required bool isOnline,
  required SharedPreferences preferences,
}) {
  return TranslationRepositoryImpl(
    dataSource,
    mlKit,
    _FakeConnectivityService(isOnline),
    preferences,
  );
}

class _FakeTranslationDataSource implements TranslationDataSource {
  _FakeTranslationDataSource({this.error});

  final DioException? error;
  final requests = <TranslationTextRequestDto>[];
  final ocrRequests = <OcrTranslationRequestDto>[];
  final ocrOptions = <Options>[];
  int documentRequests = 0;
  String? documentSourceLanguage;
  String? documentTargetLanguage;
  Options? documentOptions;

  @override
  Future<TranslationResult> translateText({
    required TranslationTextRequestDto request,
  }) async {
    requests.add(request);
    if (error != null) throw error!;
    return const TranslationResult(
      requestId: 'request-1',
      sourceLanguage: 'en',
      targetLanguage: 'vi',
      translatedText: 'Xin chào',
      cached: false,
    );
  }

  @override
  Future<OcrTranslationResult> translateOcrBlocks({
    required OcrTranslationRequestDto request,
    required Options options,
  }) async {
    ocrRequests.add(request);
    ocrOptions.add(options);
    return OcrTranslationResult(
      requestId: 'ocr-request',
      sourceLanguage: request.sourceLanguage,
      targetLanguage: request.targetLanguage,
      provider: 'cloudflare',
      blocks: request.blocks
          .map(
            (block) => OcrTranslatedBlock.fromBboxMap(
              id: block.id,
              sourceText: block.text,
              translatedText: 'translated ${block.text}',
              bboxMap: block.bbox,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<HttpResponse<List<int>>> translateDocument({
    required MultipartFile file,
    required String sourceLanguage,
    required String targetLanguage,
    required Options options,
  }) async {
    documentRequests++;
    documentSourceLanguage = sourceLanguage;
    documentTargetLanguage = targetLanguage;
    documentOptions = options;
    return HttpResponse(
      [1, 2, 3],
      Response(requestOptions: RequestOptions(path: '/translations/document/')),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMlKitTranslationService implements MlKitTranslationService {
  int translationCalls = 0;
  int batchTranslationCalls = 0;

  @override
  Future<MlKitTranslationOutput> translate({
    required String text,
    String? sourceLanguage,
    required String targetLanguage,
  }) async {
    translationCalls++;
    return MlKitTranslationOutput(
      translatedText: 'Xin chào (offline)',
      sourceLanguageCode: sourceLanguage ?? 'en',
      targetLanguageCode: targetLanguage,
    );
  }

  @override
  Future<List<MlKitTranslationOutput>> translateMany({
    required List<String> texts,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    batchTranslationCalls++;
    return texts
        .map(
          (text) => MlKitTranslationOutput(
            translatedText: 'Xin chào (offline)',
            sourceLanguageCode: sourceLanguage,
            targetLanguageCode: targetLanguage,
          ),
        )
        .toList();
  }

  @override
  Future<String?> identifyLanguage(String text) async => 'en';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConnectivityService implements ConnectivityService {
  const _FakeConnectivityService(this.isConnected);

  final bool isConnected;

  @override
  Future<bool> get isOnline async => isConnected;

  @override
  Stream<bool> get onStatusChanged => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
