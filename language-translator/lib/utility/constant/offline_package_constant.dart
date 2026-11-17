import 'package:ai_language_translator/domain/model/offline_package.dart';

// TODO: Remove mock data
abstract final class OfflinePackageConstant {
  static const List<OfflinePackage> readyPackages = [
    OfflinePackage(
      id: 'en_vi_trans',
      name: 'English - Vietnamese',
      fromLanguage: .english,
      toLanguage: .vietnamese,
      type: .translation,
      size: '45 MB',
      isReady: true,
    ),
    OfflinePackage(
      id: 'en_speech',
      name: 'English Speech Pack',
      type: .speech,
      size: '38 MB',
      isReady: true,
    ),
    OfflinePackage(
      id: 'vi_speech',
      name: 'Vietnamese Speech Pack',
      type: .speech,
      size: '32 MB',
      isReady: true,
    ),
  ];

  static const List<OfflinePackage> availablePackages = [
    OfflinePackage(
      id: 'en_ja_trans',
      name: 'English - Japanese',
      fromLanguage: .english,
      toLanguage: .japanese,
      type: .translation,
      size: '54 MB',
      isReady: false,
    ),
    OfflinePackage(
      id: 'en_de_trans',
      name: 'English - German',
      fromLanguage: .english,
      toLanguage: .german,
      type: .translation,
      size: '42 MB',
      isReady: false,
    ),
    OfflinePackage(
      id: 'en_es_trans',
      name: 'English - Spanish',
      fromLanguage: .english,
      toLanguage: .spanish,
      type: .translation,
      size: '28 MB',
      isReady: false,
    ),
    OfflinePackage(
      id: 'fr_speech',
      name: 'French Speech Pack',
      type: .speech,
      size: '31 MB',
      isReady: false,
    ),
  ];
}
