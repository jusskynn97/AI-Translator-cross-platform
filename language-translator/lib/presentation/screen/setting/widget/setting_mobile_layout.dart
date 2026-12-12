import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/common/widget/native_ad_widget.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_state.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_sections.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingMobileLayout extends StatefulWidget {
  const SettingMobileLayout({super.key});

  @override
  State<SettingMobileLayout> createState() => _SettingMobileLayoutState();
}

class _SettingMobileLayoutState extends State<SettingMobileLayout> {
  bool get _askUncertain =>
      GetIt.I<SharedPreferences>().getBool('ask_uncertain') ?? true;
  bool get _autoSaveHistory =>
      GetIt.I<SharedPreferences>().getBool('history_auto_save') ?? true;
  bool get _downloadWifiOnly =>
      GetIt.I<SharedPreferences>().getBool('download_wifi_only') ?? true;

  Future<void> _savePreference(String key, bool value) async {
    await GetIt.I<SharedPreferences>().setBool(key, value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final navigator = context.read<SettingNavigator>();
    final settingViewModel = context.read<SettingViewModel>();
    final translation = context.watch<TranslationViewModel>();
    final autoDetect = translation.state.sourceLanguage == null;
    void showLanguages() => DialogUtility.showBottomSheetModal(
      context: context,
      child: const DefaultLanguageBottomSheet(),
    );

    return Column(
      crossAxisAlignment: .start,
      spacing: 24,
      children: [
        SettingTranslationSection(
          autoDetect: autoDetect,
          languagePair:
              '${translation.state.sourceLanguage?.displayName ?? "Auto-Detect"} → ${translation.state.targetLanguage.displayName}',
          onLanguagesTap: showLanguages,
          askUncertain: _askUncertain,
          onAutoDetectChanged: (value) =>
              translation.setSourceLanguage(value ? null : .english),
          onAskUncertainChanged: (val) => _savePreference('ask_uncertain', val),
          onDefaultLanguagesTap: showLanguages,
        ),

        const NativeAdWidget(templateType: .medium),

        SettingHistorySyncSection(
          autoSaveHistory: _autoSaveHistory,
          onAutoSaveHistoryChanged: (val) =>
              _savePreference('history_auto_save', val),
          isLandscape: false,
          onViewFullHistoryTap: () => navigator.goToHistory(),
        ),

        BlocSelector<SettingViewModel, SettingState, (String?, String?)>(
          selector: (state) => (state.voiceLabel, state.speedLabel),
          builder: (context, data) {
            final (voiceLabel, speedLabel) = data;

            return SettingSpeechAudioSection(
              voiceLabel: voiceLabel,
              speedLabel: speedLabel,
              onTranslationVoiceTap: () async {
                final targetLanguage = context
                    .read<TranslationViewModel>()
                    .state
                    .targetLanguage;
                await context
                    .read<SettingNavigator>()
                    .goToSettingTranslationVoice();
                if (!mounted) return;
                await settingViewModel.loadSpeechAudioLabels(targetLanguage);
              },
              onPlaybackSpeedTap: () async {
                final targetLanguage = context
                    .read<TranslationViewModel>()
                    .state
                    .targetLanguage;
                await context
                    .read<SettingNavigator>()
                    .goToSettingPlaybackSpeed();
                if (!mounted) return;
                await settingViewModel.loadSpeechAudioLabels(targetLanguage);
              },
            );
          },
        ),

        SettingOfflineSection(
          downloadWifiOnly: _downloadWifiOnly,
          onDownloadWifiOnlyChanged: (val) =>
              _savePreference('download_wifi_only', val),
          onManageOfflinePacksTap: () => navigator.goToSettingOfflinePackage(),
        ),

        SettingPrivacySection(
          onTermsTap: () => navigator.goToTerm(),
          onPrivacyTap: () => navigator.goToPrivacy(),
          onFeedbackTap: () => navigator.goToFeedback(),
        ),
      ],
    );
  }
}
