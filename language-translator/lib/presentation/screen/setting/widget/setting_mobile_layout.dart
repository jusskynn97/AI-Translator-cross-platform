import 'package:ai_language_translator/presentation/screen/setting/widget/setting_sections.dart';
import 'package:flutter/material.dart';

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
    return Column(
      crossAxisAlignment: .start,
      children: [
        SettingTranslationSection(
          autoDetect: _autoDetect,
          askUncertain: _askUncertain,
          onAutoDetectChanged: (val) => setState(() => _autoDetect = val),
          onAskUncertainChanged: (val) => setState(() => _askUncertain = val),
        ),

        const SizedBox(height: 24),

        SettingHistorySyncSection(
          autoSaveHistory: _autoSaveHistory,
          onAutoSaveHistoryChanged: (val) =>
              setState(() => _autoSaveHistory = val),
          isLandscape: false,
        ),

        const SizedBox(height: 24),

        const SettingSpeechAudioSection(),

        const SizedBox(height: 24),

        SettingOfflineSection(
          downloadWifiOnly: _downloadWifiOnly,
          onDownloadWifiOnlyChanged: (val) =>
              setState(() => _downloadWifiOnly = val),
        ),

        const SizedBox(height: 24),

        const SettingPrivacySection(),

        const SizedBox(height: 32),
      ],
    );
  }
}
