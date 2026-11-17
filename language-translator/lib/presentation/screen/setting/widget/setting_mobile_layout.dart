import 'package:ai_language_translator/presentation/screen/setting/widget/setting_group_card.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_item_tile.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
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
        // TRANSLATION
        SettingGroupCard(
          title: context.l10n.setting_section_translation,
          children: [
            SettingItemTile(
              title: context.l10n.setting_default_languages,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: 'English \u2192 Vietnamese',
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_auto_detect_source,
              isSwitch: true,
              switchValue: _autoDetect,
              onSwitchChanged: (val) => setState(() => _autoDetect = val),
            ),
            SettingItemTile(
              title: context.l10n.setting_ask_when_uncertain,
              isSwitch: true,
              switchValue: _askUncertain,
              onSwitchChanged: (val) => setState(() => _askUncertain = val),
            ),
            SettingItemTile(
              title: context.l10n.setting_languages,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: 'English',
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
          ],
        ),

        const SizedBox(height: 24),

        // HISTORY & SYNC
        SettingGroupCard(
          title: context.l10n.setting_section_history_sync,
          children: [
            SettingItemTile(
              title: context.l10n.setting_auto_save_history,
              isSwitch: true,
              switchValue: _autoSaveHistory,
              onSwitchChanged: (val) => setState(() => _autoSaveHistory = val),
            ),
            SettingItemTile(
              title: context.l10n.setting_view_full_history,
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_clear_history,
              isDestructive: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
          ],
        ),

        const SizedBox(height: 24),

        // SPEECH & AUDIO
        SettingGroupCard(
          title: context.l10n.setting_section_speech_audio,
          children: [
            SettingItemTile(
              title: context.l10n.setting_translation_voice,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: 'Emma (UK)',
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_playback_speed,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: '1.0x',
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
          ],
        ),

        const SizedBox(height: 24),

        // OFFLINE TRANSLATION
        SettingGroupCard(
          title: context.l10n.setting_section_offline,
          children: [
            SettingItemTile(
              title: context.l10n.setting_manage_offline_packs,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: 'English \u2192 Vietnamese',
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_download_wifi_only,
              isSwitch: true,
              switchValue: _downloadWifiOnly,
              onSwitchChanged: (val) => setState(() => _downloadWifiOnly = val),
            ),
            SettingItemTile(
              title: context.l10n.setting_storage_used,
              // TODO: Hardcoded text, replace with dynamic data
              valueText: '1.2 GB',
              showChevron: false,
            ),
          ],
        ),

        const SizedBox(height: 24),

        // PRIVACY
        SettingGroupCard(
          title: context.l10n.setting_section_privacy,
          children: [
            SettingItemTile(
              title: context.l10n.setting_terms_of_service,
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_privacy_policy,
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_restore_purchase,
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
            SettingItemTile(
              title: context.l10n.setting_feedback,
              showChevron: true,
              onTap: () {
                // TODO: Handle action
              },
            ),
          ],
        ),

        const SizedBox(height: 32),
      ],
    );
  }
}
