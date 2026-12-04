import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_state.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_sections.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingTabletLayout extends StatefulWidget {
  const SettingTabletLayout({super.key});

  @override
  State<SettingTabletLayout> createState() => _SettingTabletLayoutState();
}

class _SettingTabletLayoutState extends State<SettingTabletLayout> {
  bool _autoDetect = true;
  bool _askUncertain = true;
  bool _autoSaveHistory = true;
  bool _downloadWifiOnly = true;

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;
    final navigator = context.read<SettingNavigator>();
    final settingViewModel = context.read<SettingViewModel>();

    final translationSection = SettingTranslationSection(
      autoDetect: _autoDetect,
      askUncertain: _askUncertain,
      onAutoDetectChanged: (val) => setState(() => _autoDetect = val),
      onAskUncertainChanged: (val) => setState(() => _askUncertain = val),
      onDefaultLanguagesTap: () {
        DialogUtility.showBottomSheetModal(
          context: context,
          child: const DefaultLanguageBottomSheet(),
        );
      },
    );

    final historySyncSection = SettingHistorySyncSection(
      autoSaveHistory: _autoSaveHistory,
      onAutoSaveHistoryChanged: (val) => setState(() => _autoSaveHistory = val),
      isLandscape: isLandscape,
      onViewFullHistoryTap: () => navigator.goToHistory(),
    );

    final speechAudioSection =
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
                await navigator.goToSettingPlaybackSpeed();
                if (!mounted) return;
                await settingViewModel.loadSpeechAudioLabels(targetLanguage);
              },
            );
          },
        );

    final offlineSection = SettingOfflineSection(
      downloadWifiOnly: _downloadWifiOnly,
      onDownloadWifiOnlyChanged: (val) =>
          setState(() => _downloadWifiOnly = val),
      onManageOfflinePacksTap: () => navigator.goToSettingOfflinePackage(),
    );

    final privacySection = SettingPrivacySection(
      onTermsTap: () => navigator.goToTerm(),
      onPrivacyTap: () => navigator.goToPrivacy(),
      onFeedbackTap: () => navigator.goToFeedback(),
    );

    if (isLandscape) {
      return Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(child: translationSection),
              const SizedBox(width: 24),
              Expanded(child: privacySection),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(child: historySyncSection),
              const SizedBox(width: 24),
              Expanded(child: offlineSection),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(child: speechAudioSection),
              const SizedBox(width: 24),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      );
    }

    // Tablet Portrait Layout (Single Column with Centered / Max Width)
    return Column(
      children: [
        translationSection,
        const SizedBox(height: 24),
        historySyncSection,
        const SizedBox(height: 24),
        speechAudioSection,
        const SizedBox(height: 24),
        offlineSection,
        const SizedBox(height: 24),
        privacySection,
        const SizedBox(height: 32),
      ],
    );
  }
}
