import 'package:ai_language_translator/domain/model/voice_selection_item.dart';

// TODO: Remove mock data
abstract final class VoiceConstant {
  static const List<VoiceSelectionItem> englishVoices = [
    VoiceSelectionItem(
      id: 'emma_uk',
      name: 'Emma',
      countryCode: 'UK',
      gender: .female,
      language: .english,
    ),
    VoiceSelectionItem(
      id: 'james_us',
      name: 'James',
      countryCode: 'US',
      gender: .male,
      language: .english,
    ),
    VoiceSelectionItem(
      id: 'liam_au',
      name: 'Liam',
      countryCode: 'AU',
      gender: .male,
      language: .english,
    ),
  ];

  static const List<VoiceSelectionItem> vietnameseVoices = [
    VoiceSelectionItem(
      id: 'linh_vn',
      name: 'Linh',
      countryCode: 'VN',
      gender: .female,
      language: .vietnamese,
    ),
    VoiceSelectionItem(
      id: 'minh_vn',
      name: 'Minh',
      countryCode: 'VN',
      gender: .male,
      language: .vietnamese,
    ),
  ];
}
