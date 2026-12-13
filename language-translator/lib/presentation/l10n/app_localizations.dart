import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @splash_app_title.
  ///
  /// In en, this message translates to:
  /// **'AI Language Translator'**
  String get splash_app_title;

  /// No description provided for @splash_app_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate anything. Instantly.'**
  String get splash_app_subtitle;

  /// No description provided for @home_title.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home_title;

  /// No description provided for @premium_upgrade_title_app_bar.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM UPGRADE'**
  String get premium_upgrade_title_app_bar;

  /// No description provided for @premium_upgrade_title.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get premium_upgrade_title;

  /// No description provided for @premium_upgrade_description.
  ///
  /// In en, this message translates to:
  /// **'Unlock advanced translation features and enjoy an ad-free experience.'**
  String get premium_upgrade_description;

  /// No description provided for @premium_upgrade_remove_ads.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get premium_upgrade_remove_ads;

  /// No description provided for @premium_upgrade_unlock_document.
  ///
  /// In en, this message translates to:
  /// **'Unlock document translation'**
  String get premium_upgrade_unlock_document;

  /// No description provided for @premium_upgrade_unlock_document_description.
  ///
  /// In en, this message translates to:
  /// **'Create translated PDF and DOCX files online, or translate text for copying offline.'**
  String get premium_upgrade_unlock_document_description;

  /// No description provided for @premium_upgrade_unlock_real_time.
  ///
  /// In en, this message translates to:
  /// **'Unlock real-time conversation mode'**
  String get premium_upgrade_unlock_real_time;

  /// No description provided for @premium_upgrade_unlock_real_time_description.
  ///
  /// In en, this message translates to:
  /// **'Continuously listen and translate conversations between two languages.'**
  String get premium_upgrade_unlock_real_time_description;

  /// No description provided for @premium_upgrade_choose_your_plan.
  ///
  /// In en, this message translates to:
  /// **'Choose your plan'**
  String get premium_upgrade_choose_your_plan;

  /// No description provided for @premium_upgrade_button_upgrade_to_premium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get premium_upgrade_button_upgrade_to_premium;

  /// No description provided for @premium_upgrade_annual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get premium_upgrade_annual;

  /// No description provided for @premium_upgrade_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premium_upgrade_monthly;

  /// No description provided for @premium_upgrade_year.
  ///
  /// In en, this message translates to:
  /// **' / year'**
  String get premium_upgrade_year;

  /// No description provided for @premium_upgrade_month.
  ///
  /// In en, this message translates to:
  /// **' / mo'**
  String get premium_upgrade_month;

  /// No description provided for @premium_upgrade_save.
  ///
  /// In en, this message translates to:
  /// **'Save ~{percent}%'**
  String premium_upgrade_save(Object percent);

  /// No description provided for @premium_upgrade_best_value.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get premium_upgrade_best_value;

  /// No description provided for @premium_upgrade_dot.
  ///
  /// In en, this message translates to:
  /// **'•'**
  String get premium_upgrade_dot;

  /// No description provided for @premium_upgrade_button_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get premium_upgrade_button_restore;

  /// No description provided for @premium_upgrade_button_terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get premium_upgrade_button_terms;

  /// No description provided for @premium_upgrade_button_privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get premium_upgrade_button_privacy;

  /// No description provided for @premium_upgrade_desc_subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically unless canceled. Manage your subscription through the App Store or Google Play.'**
  String get premium_upgrade_desc_subscriptions;

  /// No description provided for @premium_upgrade_payment_success.
  ///
  /// In en, this message translates to:
  /// **'Payment successful! Your account has been upgraded to Pro.'**
  String get premium_upgrade_payment_success;

  /// No description provided for @premium_upgrade_restore_success.
  ///
  /// In en, this message translates to:
  /// **'Restore successful! Your account has been upgraded to Pro.'**
  String get premium_upgrade_restore_success;

  /// No description provided for @premium_upgrade_payment_fail.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Please try again or contact support.'**
  String get premium_upgrade_payment_fail;

  /// No description provided for @premium_upgrade_restore_fail.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found to restore.'**
  String get premium_upgrade_restore_fail;

  /// No description provided for @onboarding_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboarding_skip;

  /// No description provided for @onboarding_welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to \n AI Language Translator'**
  String get onboarding_welcome;

  /// No description provided for @onboarding_introduce.
  ///
  /// In en, this message translates to:
  /// **'Experience seamless communication across borders with high-precision AI translation for professionals and travelers.'**
  String get onboarding_introduce;

  /// No description provided for @onboarding_offline_support.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode Support Included'**
  String get onboarding_offline_support;

  /// No description provided for @onboarding_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_continue;

  /// No description provided for @onboarding_question.
  ///
  /// In en, this message translates to:
  /// **'How will you use \n AI Language Translator?'**
  String get onboarding_question;

  /// No description provided for @onboarding_personalize.
  ///
  /// In en, this message translates to:
  /// **'Personalize your translation experience for better results.'**
  String get onboarding_personalize;

  /// No description provided for @onboarding_travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get onboarding_travel;

  /// No description provided for @onboarding_business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get onboarding_business;

  /// No description provided for @onboarding_education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get onboarding_education;

  /// No description provided for @onboarding_daily_life.
  ///
  /// In en, this message translates to:
  /// **'Daily Life'**
  String get onboarding_daily_life;

  /// No description provided for @onboarding_start_translating.
  ///
  /// In en, this message translates to:
  /// **'Start Translating'**
  String get onboarding_start_translating;

  /// No description provided for @nav_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// No description provided for @nav_camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get nav_camera;

  /// No description provided for @nav_voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get nav_voice;

  /// No description provided for @nav_document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get nav_document;

  /// No description provided for @nav_conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get nav_conversation;

  /// No description provided for @app_title.
  ///
  /// In en, this message translates to:
  /// **'AI Language Translator'**
  String get app_title;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @voice_ready.
  ///
  /// In en, this message translates to:
  /// **'READY TO TRANSLATE'**
  String get voice_ready;

  /// No description provided for @voice_description.
  ///
  /// In en, this message translates to:
  /// **'Press the button and start speaking. High-fidelity conversion happens in real-time'**
  String get voice_description;

  /// No description provided for @voice_start.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get voice_start;

  /// No description provided for @voice_finish.
  ///
  /// In en, this message translates to:
  /// **'Tap to finish'**
  String get voice_finish;

  /// No description provided for @voice_listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get voice_listening;

  /// No description provided for @documentation_title.
  ///
  /// In en, this message translates to:
  /// **'Translate a document'**
  String get documentation_title;

  /// No description provided for @documentation_description.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF, DOCX or TXT file to extract text and translate it.'**
  String get documentation_description;

  /// No description provided for @documentation_choose_file.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get documentation_choose_file;

  /// No description provided for @documentation_supported.
  ///
  /// In en, this message translates to:
  /// **'Supported formats: PDF, DOCX, TXT (Max 10MB)'**
  String get documentation_supported;

  /// No description provided for @documentation_file_size_limit_error.
  ///
  /// In en, this message translates to:
  /// **'File size must be less than 10MB.'**
  String get documentation_file_size_limit_error;

  /// No description provided for @documentation_about_title.
  ///
  /// In en, this message translates to:
  /// **'About document translation'**
  String get documentation_about_title;

  /// No description provided for @documentation_about_description.
  ///
  /// In en, this message translates to:
  /// **'Translate text content from supported document files quickly and clearly.'**
  String get documentation_about_description;

  /// No description provided for @documentation_supported_title.
  ///
  /// In en, this message translates to:
  /// **'Supported file types'**
  String get documentation_supported_title;

  /// No description provided for @documentation_supported_description.
  ///
  /// In en, this message translates to:
  /// **'Only PDF, DOCX and TXT documents under 10MB are supported.'**
  String get documentation_supported_description;

  /// No description provided for @documentation_text_only_title.
  ///
  /// In en, this message translates to:
  /// **'Text-only translation'**
  String get documentation_text_only_title;

  /// No description provided for @documentation_text_only_description.
  ///
  /// In en, this message translates to:
  /// **'Only textual content inside the document is translated. Text that appears inside images in the document is not translated.'**
  String get documentation_text_only_description;

  /// No description provided for @documentation_output_title.
  ///
  /// In en, this message translates to:
  /// **'Output format'**
  String get documentation_output_title;

  /// No description provided for @documentation_output_description.
  ///
  /// In en, this message translates to:
  /// **'Online PDF and DOCX translations are returned as new files, preserving the original layout and images as closely as possible. Offline and TXT translations are shown as copyable text.'**
  String get documentation_output_description;

  /// No description provided for @documentation_analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get documentation_analyzing;

  /// No description provided for @documentation_analyzing_description.
  ///
  /// In en, this message translates to:
  /// **'Extracting text and identifying context for accurate translation.'**
  String get documentation_analyzing_description;

  /// No description provided for @documentation_original.
  ///
  /// In en, this message translates to:
  /// **'ORIGINAL FILE'**
  String get documentation_original;

  /// No description provided for @documentation_preview_title.
  ///
  /// In en, this message translates to:
  /// **'Preview Document'**
  String get documentation_preview_title;

  /// No description provided for @documentation_preview_button.
  ///
  /// In en, this message translates to:
  /// **'Preview Document'**
  String get documentation_preview_button;

  /// No description provided for @documentation_translate_now_button.
  ///
  /// In en, this message translates to:
  /// **'Translate Now'**
  String get documentation_translate_now_button;

  /// No description provided for @documentation_translate_file_button.
  ///
  /// In en, this message translates to:
  /// **'Translate Document'**
  String get documentation_translate_file_button;

  /// No description provided for @documentation_file_selected.
  ///
  /// In en, this message translates to:
  /// **'Document Selected'**
  String get documentation_file_selected;

  /// No description provided for @documentation_open_external.
  ///
  /// In en, this message translates to:
  /// **'Open in system app'**
  String get documentation_open_external;

  /// No description provided for @documentation_open_translated.
  ///
  /// In en, this message translates to:
  /// **'Open translated file'**
  String get documentation_open_translated;

  /// No description provided for @documentation_change_file.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get documentation_change_file;

  /// No description provided for @documentation_preview_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading document preview...'**
  String get documentation_preview_loading;

  /// No description provided for @documentation_preview_error.
  ///
  /// In en, this message translates to:
  /// **'Unable to load document preview'**
  String get documentation_preview_error;

  /// No description provided for @documentation_preview_page_indicator.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String documentation_preview_page_indicator(int current, int total);

  /// No description provided for @documentation_unsupported_preview.
  ///
  /// In en, this message translates to:
  /// **'Preview not supported for this format. Tap the icon in the top right to open in default app.'**
  String get documentation_unsupported_preview;

  /// No description provided for @setting_preview.
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get setting_preview;

  /// No description provided for @setting_play_preview.
  ///
  /// In en, this message translates to:
  /// **'Play preview'**
  String get setting_play_preview;

  /// No description provided for @setting_preview_text.
  ///
  /// In en, this message translates to:
  /// **'This is how translated speech will sound.'**
  String get setting_preview_text;

  /// No description provided for @setting_save_speed.
  ///
  /// In en, this message translates to:
  /// **'Save speed'**
  String get setting_save_speed;

  /// No description provided for @setting_choose_voice.
  ///
  /// In en, this message translates to:
  /// **'Choose the voice used to read translated text aloud.'**
  String get setting_choose_voice;

  /// No description provided for @setting_voice_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get setting_voice_female;

  /// No description provided for @setting_voice_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get setting_voice_male;

  /// No description provided for @setting_language_voice_title.
  ///
  /// In en, this message translates to:
  /// **'{language} VOICES'**
  String setting_language_voice_title(String language);

  /// No description provided for @setting_save_voice.
  ///
  /// In en, this message translates to:
  /// **'Save voice'**
  String get setting_save_voice;

  /// No description provided for @setting_offline_title.
  ///
  /// In en, this message translates to:
  /// **'Offline Package'**
  String get setting_offline_title;

  /// No description provided for @setting_offline_storage.
  ///
  /// In en, this message translates to:
  /// **'Offline storage'**
  String get setting_offline_storage;

  /// No description provided for @setting_offline_storage_using.
  ///
  /// In en, this message translates to:
  /// **'Using {used} of {total} available'**
  String setting_offline_storage_using(String used, String total);

  /// No description provided for @setting_offline_ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get setting_offline_ready;

  /// No description provided for @setting_offline_available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get setting_offline_available;

  /// No description provided for @setting_offline_no_items.
  ///
  /// In en, this message translates to:
  /// **'No items to show'**
  String get setting_offline_no_items;

  /// No description provided for @setting_offline_text_translation_pack.
  ///
  /// In en, this message translates to:
  /// **'Text translation pack'**
  String get setting_offline_text_translation_pack;

  /// No description provided for @setting_offline_for_voice_recognition.
  ///
  /// In en, this message translates to:
  /// **'For offline voice recognition'**
  String get setting_offline_for_voice_recognition;

  /// No description provided for @setting_offline_note.
  ///
  /// In en, this message translates to:
  /// **'Offline mode supports basic text translation and short voice translation only.'**
  String get setting_offline_note;

  /// No description provided for @setting_offline_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get setting_offline_downloading;

  /// No description provided for @setting_offline_deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting...'**
  String get setting_offline_deleting;

  /// No description provided for @conversation_how_it_work.
  ///
  /// In en, this message translates to:
  /// **'HOW IT WORKS'**
  String get conversation_how_it_work;

  /// No description provided for @conversation_mode.
  ///
  /// In en, this message translates to:
  /// **'Conversation mode'**
  String get conversation_mode;

  /// No description provided for @conversation_talk_naturally.
  ///
  /// In en, this message translates to:
  /// **'Talk naturally. The app listens continuously and translates aftereach speaker pauses.'**
  String get conversation_talk_naturally;

  /// No description provided for @conversation_choose_language.
  ///
  /// In en, this message translates to:
  /// **'Choose languages for both speakers'**
  String get conversation_choose_language;

  /// No description provided for @conversation_start_speak.
  ///
  /// In en, this message translates to:
  /// **'Tap Start and speak naturally'**
  String get conversation_start_speak;

  /// No description provided for @conversation_translation_appear.
  ///
  /// In en, this message translates to:
  /// **'Translation appears after each short pause'**
  String get conversation_translation_appear;

  /// No description provided for @conversation_keep_open.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open while the session is listening.'**
  String get conversation_keep_open;

  /// No description provided for @conversation_best_result.
  ///
  /// In en, this message translates to:
  /// **'Best results: speak one at a time and pause briefly after each sentence.'**
  String get conversation_best_result;

  /// No description provided for @speaker_a.
  ///
  /// In en, this message translates to:
  /// **'SPEAKER A'**
  String get speaker_a;

  /// No description provided for @speaker_b.
  ///
  /// In en, this message translates to:
  /// **'SPEAKER B'**
  String get speaker_b;

  /// No description provided for @start_translating.
  ///
  /// In en, this message translates to:
  /// **'Start Translating'**
  String get start_translating;

  /// No description provided for @auto_detect.
  ///
  /// In en, this message translates to:
  /// **'Auto-Detect'**
  String get auto_detect;

  /// No description provided for @select_language.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get select_language;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @conversation_speak_naturally_hint.
  ///
  /// In en, this message translates to:
  /// **'Speak naturally. Translation will appear after a short pause'**
  String get conversation_speak_naturally_hint;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @view_all_history.
  ///
  /// In en, this message translates to:
  /// **'View All History'**
  String get view_all_history;

  /// No description provided for @recent_activity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recent_activity;

  /// No description provided for @title_example_card.
  ///
  /// In en, this message translates to:
  /// **'Examples of '**
  String get title_example_card;

  /// No description provided for @title_definition_card.
  ///
  /// In en, this message translates to:
  /// **'Definition of '**
  String get title_definition_card;

  /// No description provided for @title_translation_card.
  ///
  /// In en, this message translates to:
  /// **'Translation of '**
  String get title_translation_card;

  /// No description provided for @type_something.
  ///
  /// In en, this message translates to:
  /// **'Type something...'**
  String get type_something;

  /// No description provided for @time_minute_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a minute ago} other{{count} minutes ago}}'**
  String time_minute_ago(int count);

  /// No description provided for @time_hour_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{an hour ago} other{{count} hours ago}}'**
  String time_hour_ago(int count);

  /// No description provided for @time_day_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a day ago} other{{count} days ago}}'**
  String time_day_ago(int count);

  /// No description provided for @time_month_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a month ago} other{{count} months ago}}'**
  String time_month_ago(int count);

  /// No description provided for @time_year_ago.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{a year ago} other{{count} years ago}}'**
  String time_year_ago(int count);

  /// No description provided for @report_description.
  ///
  /// In en, this message translates to:
  /// **'Tell us what seems wrong with this translation. Your feedback helps improve future results.'**
  String get report_description;

  /// No description provided for @report_original_text_title.
  ///
  /// In en, this message translates to:
  /// **'ORIGINAL TEXT'**
  String get report_original_text_title;

  /// No description provided for @report_translated_text_title.
  ///
  /// In en, this message translates to:
  /// **'TRANSLATED TEXT'**
  String get report_translated_text_title;

  /// No description provided for @report_source_prefix.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String report_source_prefix(String source);

  /// No description provided for @report_issue_title.
  ///
  /// In en, this message translates to:
  /// **'What is the issue?'**
  String get report_issue_title;

  /// No description provided for @report_issue_incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect translation'**
  String get report_issue_incorrect;

  /// No description provided for @report_issue_incomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete translation'**
  String get report_issue_incomplete;

  /// No description provided for @report_issue_wrong_language.
  ///
  /// In en, this message translates to:
  /// **'Wrong language detected'**
  String get report_issue_wrong_language;

  /// No description provided for @report_issue_grammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar or wording issue'**
  String get report_issue_grammar;

  /// No description provided for @report_issue_audio_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Audio and text do not match'**
  String get report_issue_audio_mismatch;

  /// No description provided for @report_issue_offensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or unsafe content'**
  String get report_issue_offensive;

  /// No description provided for @report_issue_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get report_issue_other;

  /// No description provided for @report_details_title.
  ///
  /// In en, this message translates to:
  /// **'Additional details'**
  String get report_details_title;

  /// No description provided for @report_details_hint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue (optional)'**
  String get report_details_hint;

  /// No description provided for @report_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get report_submit;

  /// No description provided for @report_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get report_cancel;

  /// No description provided for @report_submitted_success.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully!'**
  String get report_submitted_success;

  /// No description provided for @setting_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get setting_title;

  /// No description provided for @setting_section_translation.
  ///
  /// In en, this message translates to:
  /// **'TRANSLATION'**
  String get setting_section_translation;

  /// No description provided for @setting_default_languages.
  ///
  /// In en, this message translates to:
  /// **'Default languages'**
  String get setting_default_languages;

  /// No description provided for @setting_auto_detect_source.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect source language'**
  String get setting_auto_detect_source;

  /// No description provided for @setting_ask_when_uncertain.
  ///
  /// In en, this message translates to:
  /// **'Ask when detection is uncertain'**
  String get setting_ask_when_uncertain;

  /// No description provided for @setting_languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get setting_languages;

  /// No description provided for @setting_section_history_sync.
  ///
  /// In en, this message translates to:
  /// **'HISTORY & SYNC'**
  String get setting_section_history_sync;

  /// No description provided for @setting_auto_save_history.
  ///
  /// In en, this message translates to:
  /// **'Auto-save history'**
  String get setting_auto_save_history;

  /// No description provided for @setting_view_full_history.
  ///
  /// In en, this message translates to:
  /// **'View full history'**
  String get setting_view_full_history;

  /// No description provided for @setting_clear_history.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get setting_clear_history;

  /// No description provided for @setting_clear_history_description.
  ///
  /// In en, this message translates to:
  /// **'This will remove your saved translation history from this device.'**
  String get setting_clear_history_description;

  /// No description provided for @setting_section_speech_audio.
  ///
  /// In en, this message translates to:
  /// **'SPEECH & AUDIO'**
  String get setting_section_speech_audio;

  /// No description provided for @setting_translation_voice.
  ///
  /// In en, this message translates to:
  /// **'Translation voice'**
  String get setting_translation_voice;

  /// No description provided for @setting_playback_speed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get setting_playback_speed;

  /// No description provided for @setting_section_offline.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE TRANSLATION'**
  String get setting_section_offline;

  /// No description provided for @setting_manage_offline_packs.
  ///
  /// In en, this message translates to:
  /// **'Manage offline packs'**
  String get setting_manage_offline_packs;

  /// No description provided for @setting_download_wifi_only.
  ///
  /// In en, this message translates to:
  /// **'Download over Wi-Fi only'**
  String get setting_download_wifi_only;

  /// No description provided for @setting_storage_used.
  ///
  /// In en, this message translates to:
  /// **'Storage used'**
  String get setting_storage_used;

  /// No description provided for @setting_section_privacy.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY'**
  String get setting_section_privacy;

  /// No description provided for @setting_terms_of_service.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get setting_terms_of_service;

  /// No description provided for @setting_privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get setting_privacy_policy;

  /// No description provided for @setting_restore_purchase.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchase'**
  String get setting_restore_purchase;

  /// No description provided for @setting_feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get setting_feedback;

  /// No description provided for @history_title.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history_title;

  /// No description provided for @history_search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search history...'**
  String get history_search_placeholder;

  /// No description provided for @history_recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get history_recent;

  /// No description provided for @history_section_pinned.
  ///
  /// In en, this message translates to:
  /// **'PINNED'**
  String get history_section_pinned;

  /// No description provided for @history_section_today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get history_section_today;

  /// No description provided for @history_section_more.
  ///
  /// In en, this message translates to:
  /// **'MORE'**
  String get history_section_more;

  /// No description provided for @history_detail_title.
  ///
  /// In en, this message translates to:
  /// **'History Detail'**
  String get history_detail_title;

  /// No description provided for @history_empty.
  ///
  /// In en, this message translates to:
  /// **'No translation history yet'**
  String get history_empty;

  /// No description provided for @history_no_search_results.
  ///
  /// In en, this message translates to:
  /// **'No translations found for \"{query}\"'**
  String history_no_search_results(String query);

  /// No description provided for @history_copied_source.
  ///
  /// In en, this message translates to:
  /// **'Copied source text'**
  String get history_copied_source;

  /// No description provided for @history_copied_target.
  ///
  /// In en, this message translates to:
  /// **'Copied translated text'**
  String get history_copied_target;

  /// No description provided for @delete_from_history.
  ///
  /// In en, this message translates to:
  /// **'Delete from history'**
  String get delete_from_history;

  /// No description provided for @default_languages_title.
  ///
  /// In en, this message translates to:
  /// **'Default languages'**
  String get default_languages_title;

  /// No description provided for @default_languages_description.
  ///
  /// In en, this message translates to:
  /// **'Choose the default language pair used across translation features.'**
  String get default_languages_description;

  /// No description provided for @default_languages_source_label.
  ///
  /// In en, this message translates to:
  /// **'SOURCE LANGUAGE'**
  String get default_languages_source_label;

  /// No description provided for @default_languages_target_label.
  ///
  /// In en, this message translates to:
  /// **'TARGET LANGUAGE'**
  String get default_languages_target_label;

  /// No description provided for @default_languages_note.
  ///
  /// In en, this message translates to:
  /// **'These languages will be used as the default pair on translation screens.'**
  String get default_languages_note;

  /// No description provided for @default_languages_save_changes.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get default_languages_save_changes;

  /// No description provided for @home_hint_tap_to_type.
  ///
  /// In en, this message translates to:
  /// **'Tap to type...'**
  String get home_hint_tap_to_type;

  /// No description provided for @feedback_title_app_bar.
  ///
  /// In en, this message translates to:
  /// **'AI Language Translator'**
  String get feedback_title_app_bar;

  /// No description provided for @feedback_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your thoughts, suggestions, or issues with us.'**
  String get feedback_subtitle;

  /// No description provided for @feedback_label_your_feedback.
  ///
  /// In en, this message translates to:
  /// **'YOUR FEEDBACK'**
  String get feedback_label_your_feedback;

  /// No description provided for @feedback_hint_your_feedback.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you think about the app...'**
  String get feedback_hint_your_feedback;

  /// No description provided for @feedback_label_email_optional.
  ///
  /// In en, this message translates to:
  /// **'EMAIL (OPTIONAL)'**
  String get feedback_label_email_optional;

  /// No description provided for @feedback_hint_email_optional.
  ///
  /// In en, this message translates to:
  /// **'Enter your email if you\'d like a reply'**
  String get feedback_hint_email_optional;

  /// No description provided for @feedback_button_send.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedback_button_send;

  /// No description provided for @feedback_button_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get feedback_button_cancel;

  /// No description provided for @feedback_offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get feedback_offline;

  /// No description provided for @feedback_success.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get feedback_success;

  /// No description provided for @camera_permission_title.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Required'**
  String get camera_permission_title;

  /// No description provided for @camera_permission_description.
  ///
  /// In en, this message translates to:
  /// **'Please allow camera access to scan and translate text instantly.'**
  String get camera_permission_description;

  /// No description provided for @camera_grant_permission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get camera_grant_permission;

  /// No description provided for @camera_open_settings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get camera_open_settings;

  /// No description provided for @camera_scan_hint.
  ///
  /// In en, this message translates to:
  /// **'Point camera at text to translate'**
  String get camera_scan_hint;

  /// No description provided for @camera_initializing.
  ///
  /// In en, this message translates to:
  /// **'Starting camera...'**
  String get camera_initializing;

  /// No description provided for @camera_permission_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Allow Camera Access?'**
  String get camera_permission_dialog_title;

  /// No description provided for @camera_permission_dialog_description.
  ///
  /// In en, this message translates to:
  /// **'We need access to your camera to scan and translate text in real-time.'**
  String get camera_permission_dialog_description;

  /// No description provided for @camera_permission_dialog_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get camera_permission_dialog_yes;

  /// No description provided for @camera_permission_dialog_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get camera_permission_dialog_no;

  /// No description provided for @no_internet_connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get no_internet_connection;

  /// No description provided for @something_went_wrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get something_went_wrong;

  /// No description provided for @document_pro_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Unlock Document Translation'**
  String get document_pro_dialog_title;

  /// No description provided for @document_pro_dialog_description.
  ///
  /// In en, this message translates to:
  /// **'Document translation is available exclusively for Pro members. Upgrade now to translate PDF, DOCX and TXT documents effortlessly.'**
  String get document_pro_dialog_description;

  /// No description provided for @document_pro_dialog_upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get document_pro_dialog_upgrade;

  /// No description provided for @document_pro_dialog_cancel.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get document_pro_dialog_cancel;

  /// No description provided for @conversation_coming_soon_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get conversation_coming_soon_dialog_title;

  /// No description provided for @conversation_coming_soon_dialog_description.
  ///
  /// In en, this message translates to:
  /// **'Real-time conversation mode is currently under development. Stay tuned for future updates!'**
  String get conversation_coming_soon_dialog_description;

  /// No description provided for @conversation_coming_soon_dialog_button.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get conversation_coming_soon_dialog_button;

  /// No description provided for @dialog_advertisement_title.
  ///
  /// In en, this message translates to:
  /// **'Featured App'**
  String get dialog_advertisement_title;

  /// No description provided for @dialog_advertisement_download.
  ///
  /// In en, this message translates to:
  /// **'Install Now'**
  String get dialog_advertisement_download;

  /// No description provided for @dialog_advertisement_sponsored.
  ///
  /// In en, this message translates to:
  /// **'Must Try'**
  String get dialog_advertisement_sponsored;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
