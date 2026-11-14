// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home_title => 'Home';

  @override
  String get premium_upgrade_title_app_bar => 'PREMIUM UPGRADE';

  @override
  String get premium_upgrade_title => 'Go Premium';

  @override
  String get premium_upgrade_description =>
      'Unlock advanced translation features and enjoy an ad-free experience.';

  @override
  String get premium_upgrade_remove_ads => 'Remove ads';

  @override
  String get premium_upgrade_unlock_document => 'Unlock document translation';

  @override
  String get premium_upgrade_unlock_document_description =>
      'Translate PDF and DOCX files into copyable text.';

  @override
  String get premium_upgrade_unlock_real_time =>
      'Unlock real-time conversation mode';

  @override
  String get premium_upgrade_unlock_real_time_description =>
      'Continuously listen and translate conversations between two languages.';

  @override
  String get premium_upgrade_choose_your_plan => 'Choose your plan';

  @override
  String get premium_upgrade_button_upgrade_to_premium => 'Upgrade to Premium';

  @override
  String get premium_upgrade_annual => 'Annual';

  @override
  String get premium_upgrade_monthly => 'Monthly';

  @override
  String get premium_upgrade_year => ' / year';

  @override
  String get premium_upgrade_month => ' / mo';

  @override
  String premium_upgrade_save(Object percent) {
    return 'Save ~$percent%';
  }

  @override
  String get premium_upgrade_best_value => 'BEST VALUE';

  @override
  String get premium_upgrade_dot => '•';

  @override
  String get premium_upgrade_button_restore => 'Restore purchase';

  @override
  String get premium_upgrade_button_terms => 'Terms';

  @override
  String get premium_upgrade_button_privacy => 'Privacy';

  @override
  String get premium_upgrade_desc_subscriptions =>
      'Subscriptions renew automatically unless canceled. Manage your subscription through the App Store or Google Play.';

  @override
  String get onboarding_skip => 'Skip';

  @override
  String get onboarding_welcome => 'Welcome to \n AI Language Translator';

  @override
  String get onboarding_introduce =>
      'Experience seamless communication across borders with high-precision AI translation for professionals and travelers.';

  @override
  String get onboarding_offline_support => 'Offline Mode Support Included';

  @override
  String get onboarding_continue => 'Continue';

  @override
  String get onboarding_question =>
      'How will you use \n AI Language Translator?';

  @override
  String get onboarding_personalize =>
      'Personalize your translation experience for better results.';

  @override
  String get onboarding_travel => 'Travel';

  @override
  String get onboarding_business => 'Business';

  @override
  String get onboarding_education => 'Education';

  @override
  String get onboarding_daily_life => 'Daily Life';

  @override
  String get onboarding_start_translating => 'Start Translating';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_camera => 'Camera';

  @override
  String get nav_voice => 'Voice';

  @override
  String get nav_document => 'Document';

  @override
  String get nav_conversation => 'Conversation';

  @override
  String get app_title => 'AI Language Translator';

  @override
  String get voice_ready => 'READY TO TRANSLATE';

  @override
  String get voice_description =>
      'Press the button and start speaking. High-fidelity conversion happens in real-time';

  @override
  String get voice_start => 'Tap to start';

  @override
  String get voice_finish => 'Tap to finish';

  @override
  String get voice_listening => 'Listening...';

  @override
  String get setting_preview => 'PREVIEW';

  @override
  String get setting_play_preview => 'Play preview';

  @override
  String get setting_preview_text =>
      'This is how translated speech will sound.';

  @override
  String get setting_save_speed => 'Save speed';

  @override
  String get auto_detect => 'Auto-Detect';

  @override
  String get select_language => 'Select Language';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get clear => 'Clear';

  @override
  String get view_all_history => 'View All History';

  @override
  String get recent_activity => 'Recent Activity';

  @override
  String get type_something => 'Type something...';

  @override
  String time_hour_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: 'an hour ago',
    );
    return '$_temp0';
  }
}
