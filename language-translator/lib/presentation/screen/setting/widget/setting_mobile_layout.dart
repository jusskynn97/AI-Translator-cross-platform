import 'package:ai_language_translator/presentation/common/widget/default_language_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/common/widget/native_ad_widget.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart';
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
  bool _autoDetect = true;
  bool _askUncertain = true;
  bool _autoSaveHistory = true;
  bool _downloadWifiOnly = true;

  @override
  Widget build(BuildContext context) {
    final navigator = context.read<SettingNavigator>();

    return Column(
      crossAxisAlignment: .start,
      spacing: 24,
      children: [
        SettingTranslationSection(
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
        ),

        const NativeAdWidget(templateType: .medium),

        SettingHistorySyncSection(
          autoSaveHistory: _autoSaveHistory,
          onAutoSaveHistoryChanged: (val) =>
              setState(() => _autoSaveHistory = val),
          isLandscape: false,
          onViewFullHistoryTap: () => navigator.goToHistory(),
        ),

        SettingSpeechAudioSection(
          onTranslationVoiceTap: () => navigator.goToSettingTranslationVoice(),
          onPlaybackSpeedTap: () => navigator.goToSettingPlaybackSpeed(),
        ),

        SettingOfflineSection(
          downloadWifiOnly: _downloadWifiOnly,
          onDownloadWifiOnlyChanged: (val) =>
              setState(() => _downloadWifiOnly = val),
          onManageOfflinePacksTap: () => navigator.goToSettingOfflinePackage(),
        ),

        const SizedBox(height: 32),
      ],
    );
  }
}
