// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splash_app_title => 'AI Language Translator';

  @override
  String get splash_app_subtitle => 'Translate anything. Instantly.';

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
      'Create translated PDF and DOCX files online, or translate text for copying offline.';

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
  String get premium_upgrade_payment_success =>
      'Payment successful! Your account has been upgraded to Pro.';

  @override
  String get premium_upgrade_restore_success =>
      'Restore successful! Your account has been upgraded to Pro.';

  @override
  String get premium_upgrade_payment_fail =>
      'Payment failed. Please try again or contact support.';

  @override
  String get premium_upgrade_restore_fail =>
      'No active subscription found to restore.';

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
  String get offline => 'Offline';

  @override
  String get online => 'Online';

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
  String get documentation_title => 'Translate a document';

  @override
  String get documentation_description =>
      'Upload a PDF, DOCX or TXT file to extract text and translate it.';

  @override
  String get documentation_choose_file => 'Choose file';

  @override
  String get documentation_supported =>
      'Supported formats: PDF, DOCX, TXT (Max 10MB)';

  @override
  String get documentation_file_size_limit_error =>
      'File size must be less than 10MB.';

  @override
  String get documentation_about_title => 'About document translation';

  @override
  String get documentation_about_description =>
      'Translate text content from supported document files quickly and clearly.';

  @override
  String get documentation_supported_title => 'Supported file types';

  @override
  String get documentation_supported_description =>
      'Only PDF, DOCX and TXT documents under 10MB are supported.';

  @override
  String get documentation_text_only_title => 'Text-only translation';

  @override
  String get documentation_text_only_description =>
      'Only textual content inside the document is translated. Text that appears inside images in the document is not translated.';

  @override
  String get documentation_output_title => 'Output format';

  @override
  String get documentation_output_description =>
      'Online PDF and DOCX translations are returned as new files, preserving the original layout and images as closely as possible. Offline and TXT translations are shown as copyable text.';

  @override
  String get documentation_analyzing => 'Analyzing...';

  @override
  String get documentation_analyzing_description =>
      'Extracting text and identifying context for accurate translation.';

  @override
  String get documentation_original => 'ORIGINAL FILE';

  @override
  String get documentation_preview_title => 'Preview Document';

  @override
  String get documentation_preview_button => 'Preview Document';

  @override
  String get documentation_translate_now_button => 'Translate Now';

  @override
  String get documentation_translate_file_button => 'Translate Document';

  @override
  String get documentation_file_selected => 'Document Selected';

  @override
  String get documentation_open_external => 'Open in system app';

  @override
  String get documentation_open_translated => 'Open translated file';

  @override
  String get documentation_change_file => 'Choose another file';

  @override
  String get documentation_preview_loading => 'Loading document preview...';

  @override
  String get documentation_preview_error => 'Unable to load document preview';

  @override
  String documentation_preview_page_indicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get documentation_unsupported_preview =>
      'Preview not supported for this format. Tap the icon in the top right to open in default app.';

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
  String get setting_choose_voice =>
      'Choose the voice used to read translated text aloud.';

  @override
  String get setting_voice_female => 'Female';

  @override
  String get setting_voice_male => 'Male';

  @override
  String setting_language_voice_title(String language) {
    return '$language VOICES';
  }

  @override
  String get setting_save_voice => 'Save voice';

  @override
  String get setting_offline_title => 'Offline Package';

  @override
  String get setting_offline_storage => 'Offline storage';

  @override
  String setting_offline_storage_using(String used, String total) {
    return 'Using $used of $total available';
  }

  @override
  String get setting_offline_ready => 'Ready';

  @override
  String get setting_offline_available => 'Available';

  @override
  String get setting_offline_no_items => 'No items to show';

  @override
  String get setting_offline_text_translation_pack => 'Text translation pack';

  @override
  String get setting_offline_for_voice_recognition =>
      'For offline voice recognition';

  @override
  String get setting_offline_note =>
      'Offline mode supports basic text translation and short voice translation only.';

  @override
  String get setting_offline_downloading => 'Downloading...';

  @override
  String get setting_offline_deleting => 'Deleting...';

  @override
  String get conversation_how_it_work => 'HOW IT WORKS';

  @override
  String get conversation_mode => 'Conversation mode';

  @override
  String get conversation_talk_naturally =>
      'Talk naturally. The app listens continuously and translates aftereach speaker pauses.';

  @override
  String get conversation_choose_language =>
      'Choose languages for both speakers';

  @override
  String get conversation_start_speak => 'Tap Start and speak naturally';

  @override
  String get conversation_translation_appear =>
      'Translation appears after each short pause';

  @override
  String get conversation_keep_open =>
      'Keep the app open while the session is listening.';

  @override
  String get conversation_best_result =>
      'Best results: speak one at a time and pause briefly after each sentence.';

  @override
  String get speaker_a => 'SPEAKER A';

  @override
  String get speaker_b => 'SPEAKER B';

  @override
  String get start_translating => 'Start Translating';

  @override
  String get auto_detect => 'Auto-Detect';

  @override
  String get select_language => 'Select Language';

  @override
  String get cancel => 'Cancel';

  @override
  String get copy => 'Copy';

  @override
  String get listen => 'Listen';

  @override
  String get conversation_speak_naturally_hint =>
      'Speak naturally. Translation will appear after a short pause';

  @override
  String get back => 'Back';

  @override
  String get clear => 'Clear';

  @override
  String get view_all_history => 'View All History';

  @override
  String get recent_activity => 'Recent Activity';

  @override
  String get title_example_card => 'Examples of ';

  @override
  String get title_definition_card => 'Definition of ';

  @override
  String get title_translation_card => 'Translation of ';

  @override
  String get type_something => 'Type something...';

  @override
  String time_minute_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: 'a minute ago',
    );
    return '$_temp0';
  }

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

  @override
  String time_day_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'a day ago',
    );
    return '$_temp0';
  }

  @override
  String time_month_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: 'a month ago',
    );
    return '$_temp0';
  }

  @override
  String time_year_ago(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: 'a year ago',
    );
    return '$_temp0';
  }

  @override
  String get report_description =>
      'Tell us what seems wrong with this translation. Your feedback helps improve future results.';

  @override
  String get report_original_text_title => 'ORIGINAL TEXT';

  @override
  String get report_translated_text_title => 'TRANSLATED TEXT';

  @override
  String report_source_prefix(String source) {
    return 'Source: $source';
  }

  @override
  String get report_issue_title => 'What is the issue?';

  @override
  String get report_issue_incorrect => 'Incorrect translation';

  @override
  String get report_issue_incomplete => 'Incomplete translation';

  @override
  String get report_issue_wrong_language => 'Wrong language detected';

  @override
  String get report_issue_grammar => 'Grammar or wording issue';

  @override
  String get report_issue_audio_mismatch => 'Audio and text do not match';

  @override
  String get report_issue_offensive => 'Offensive or unsafe content';

  @override
  String get report_issue_other => 'Other';

  @override
  String get report_details_title => 'Additional details';

  @override
  String get report_details_hint => 'Describe the issue (optional)';

  @override
  String get report_submit => 'Submit report';

  @override
  String get report_cancel => 'Cancel';

  @override
  String get report_submitted_success => 'Report submitted successfully!';

  @override
  String get setting_title => 'Settings';

  @override
  String get setting_section_translation => 'TRANSLATION';

  @override
  String get setting_default_languages => 'Default languages';

  @override
  String get setting_auto_detect_source => 'Auto-detect source language';

  @override
  String get setting_ask_when_uncertain => 'Ask when detection is uncertain';

  @override
  String get setting_languages => 'Languages';

  @override
  String get setting_section_history_sync => 'HISTORY & SYNC';

  @override
  String get setting_auto_save_history => 'Auto-save history';

  @override
  String get setting_view_full_history => 'View full history';

  @override
  String get setting_clear_history => 'Clear history';

  @override
  String get setting_clear_history_description =>
      'This will remove your saved translation history from this device.';

  @override
  String get setting_section_speech_audio => 'SPEECH & AUDIO';

  @override
  String get setting_translation_voice => 'Translation voice';

  @override
  String get setting_playback_speed => 'Playback speed';

  @override
  String get setting_section_offline => 'OFFLINE TRANSLATION';

  @override
  String get setting_manage_offline_packs => 'Manage offline packs';

  @override
  String get setting_download_wifi_only => 'Download over Wi-Fi only';

  @override
  String get setting_storage_used => 'Storage used';

  @override
  String get setting_section_privacy => 'PRIVACY';

  @override
  String get setting_terms_of_service => 'Terms of Service';

  @override
  String get setting_privacy_policy => 'Privacy Policy';

  @override
  String get setting_restore_purchase => 'Restore Purchase';

  @override
  String get setting_feedback => 'Feedback';

  @override
  String get history_title => 'History';

  @override
  String get history_search_placeholder => 'Search history...';

  @override
  String get history_recent => 'Recent';

  @override
  String get history_section_pinned => 'PINNED';

  @override
  String get history_section_today => 'TODAY';

  @override
  String get history_section_more => 'MORE';

  @override
  String get history_detail_title => 'History Detail';

  @override
  String get history_empty => 'No translation history yet';

  @override
  String history_no_search_results(String query) {
    return 'No translations found for \"$query\"';
  }

  @override
  String get history_copied_source => 'Copied source text';

  @override
  String get history_copied_target => 'Copied translated text';

  @override
  String get delete_from_history => 'Delete from history';

  @override
  String get default_languages_title => 'Default languages';

  @override
  String get default_languages_description =>
      'Choose the default language pair used across translation features.';

  @override
  String get default_languages_source_label => 'SOURCE LANGUAGE';

  @override
  String get default_languages_target_label => 'TARGET LANGUAGE';

  @override
  String get default_languages_note =>
      'These languages will be used as the default pair on translation screens.';

  @override
  String get default_languages_save_changes => 'Save changes';

  @override
  String get home_hint_tap_to_type => 'Tap to type...';

  @override
  String get feedback_title_app_bar => 'AI Language Translator';

  @override
  String get feedback_subtitle =>
      'Share your thoughts, suggestions, or issues with us.';

  @override
  String get feedback_label_your_feedback => 'YOUR FEEDBACK';

  @override
  String get feedback_hint_your_feedback =>
      'Tell us what you think about the app...';

  @override
  String get feedback_label_email_optional => 'EMAIL (OPTIONAL)';

  @override
  String get feedback_hint_email_optional =>
      'Enter your email if you\'d like a reply';

  @override
  String get feedback_button_send => 'Send feedback';

  @override
  String get feedback_button_cancel => 'Cancel';

  @override
  String get feedback_offline => 'Offline';

  @override
  String get feedback_success => 'Thank you for your feedback!';

  @override
  String get camera_permission_title => 'Camera Permission Required';

  @override
  String get camera_permission_description =>
      'Please allow camera access to scan and translate text instantly.';

  @override
  String get camera_grant_permission => 'Grant Permission';

  @override
  String get camera_open_settings => 'Open Settings';

  @override
  String get camera_scan_hint => 'Point camera at text to translate';

  @override
  String get camera_initializing => 'Starting camera...';

  @override
  String get camera_permission_dialog_title => 'Allow Camera Access?';

  @override
  String get camera_permission_dialog_description =>
      'We need access to your camera to scan and translate text in real-time.';

  @override
  String get camera_permission_dialog_yes => 'Yes';

  @override
  String get camera_permission_dialog_no => 'No';

  @override
  String get no_internet_connection => 'No internet connection';

  @override
  String get something_went_wrong => 'Something went wrong. Please try again.';

  @override
  String get document_pro_dialog_title => 'Unlock Document Translation';

  @override
  String get document_pro_dialog_description =>
      'Document translation is available exclusively for Pro members. Upgrade now to translate PDF, DOCX and TXT documents effortlessly.';

  @override
  String get document_pro_dialog_upgrade => 'Upgrade to Pro';

  @override
  String get document_pro_dialog_cancel => 'Maybe Later';

  @override
  String get conversation_coming_soon_dialog_title => 'Coming Soon';

  @override
  String get conversation_coming_soon_dialog_description =>
      'Real-time conversation mode is currently under development. Stay tuned for future updates!';

  @override
  String get conversation_coming_soon_dialog_button => 'Got It';

  @override
  String get dialog_advertisement_title => 'Featured App';

  @override
  String get dialog_advertisement_download => 'Install Now';

  @override
  String get dialog_advertisement_sponsored => 'Must Try';
}
