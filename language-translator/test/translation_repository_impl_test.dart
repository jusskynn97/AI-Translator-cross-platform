import 'package:ai_language_translator/domain/model/translation_result.dart';
import 'package:ai_language_translator/network/data_source/translation_data_source.dart';
import 'package:ai_language_translator/network/dto/request/translation_text_request_dto.dart';
import 'package:ai_language_translator/network/repository_implementation/translation_repository_impl.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:ai_language_translator/service/mlkit_translation_service/mlkit_translation_service.dart';
import 'package:ai_language_translator/utility/helper/result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
}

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
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMlKitTranslationService implements MlKitTranslationService {
  int translationCalls = 0;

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
