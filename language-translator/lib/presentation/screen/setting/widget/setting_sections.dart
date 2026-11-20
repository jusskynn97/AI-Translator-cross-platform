import 'package:ai_language_translator/presentation/common/widget/clear_bottom_sheet_content.dart';
import 'package:flutter/material.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_group_card.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_item_tile.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';

/// Section widget for Translation settings.
class SettingTranslationSection extends StatelessWidget {
  const SettingTranslationSection({
    super.key,
    required this.autoDetect,
    required this.askUncertain,
    required this.onAutoDetectChanged,
    required this.onAskUncertainChanged,
    this.onDefaultLanguagesTap,
    this.onLanguagesTap,
  });

  final bool autoDetect;
  final bool askUncertain;
  final ValueChanged<bool> onAutoDetectChanged;
  final ValueChanged<bool> onAskUncertainChanged;
  final VoidCallback? onDefaultLanguagesTap;
  final VoidCallback? onLanguagesTap;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_translation,
      children: [
        SettingItemTile(
          title: context.l10n.setting_default_languages,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: 'English \u2192 Vietnamese',
          showChevron: true,
          onTap: onDefaultLanguagesTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_auto_detect_source,
          isSwitch: true,
          switchValue: autoDetect,
          onSwitchChanged: onAutoDetectChanged,
        ),
        SettingItemTile(
          title: context.l10n.setting_ask_when_uncertain,
          isSwitch: true,
          switchValue: askUncertain,
          onSwitchChanged: onAskUncertainChanged,
        ),
        SettingItemTile(
          title: context.l10n.setting_languages,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: 'English',
          showChevron: true,
          onTap: onLanguagesTap,
        ),
      ],
    );
  }
}

/// Section widget for History & Sync settings.
class SettingHistorySyncSection extends StatelessWidget {
  const SettingHistorySyncSection({
    super.key,
    required this.autoSaveHistory,
    required this.onAutoSaveHistoryChanged,
    this.onViewFullHistoryTap,
    this.isLandscape,
  });

  final bool autoSaveHistory;
  final ValueChanged<bool> onAutoSaveHistoryChanged;
  final VoidCallback? onViewFullHistoryTap;
  final bool? isLandscape;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_history_sync,
      children: [
        SettingItemTile(
          title: context.l10n.setting_auto_save_history,
          isSwitch: true,
          switchValue: autoSaveHistory,
          onSwitchChanged: onAutoSaveHistoryChanged,
        ),
        SettingItemTile(
          title: context.l10n.setting_view_full_history,
          showChevron: true,
          onTap: onViewFullHistoryTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_clear_history,
          isDestructive: true,
          onTap: () {
            DialogUtility.showBottomSheetModal(
              context: context,
              child: ClearBottomSheetContent(
                onConfirm: () {
                  Navigator.pop(context);
                  // TODO: Handle clear history logic
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Section widget for Speech & Audio settings.
class SettingSpeechAudioSection extends StatelessWidget {
  const SettingSpeechAudioSection({
    super.key,
    this.onTranslationVoiceTap,
    this.onPlaybackSpeedTap,
  });

  final VoidCallback? onTranslationVoiceTap;
  final VoidCallback? onPlaybackSpeedTap;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_speech_audio,
      children: [
        SettingItemTile(
          title: context.l10n.setting_translation_voice,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: 'Emma (UK)',
          showChevron: true,
          onTap: onTranslationVoiceTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_playback_speed,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: '1.0x',
          showChevron: true,
          onTap: onPlaybackSpeedTap,
        ),
      ],
    );
  }
}

/// Section widget for Offline Translation settings.
class SettingOfflineSection extends StatelessWidget {
  const SettingOfflineSection({
    super.key,
    required this.downloadWifiOnly,
    required this.onDownloadWifiOnlyChanged,
    this.onManageOfflinePacksTap,
  });

  final bool downloadWifiOnly;
  final ValueChanged<bool> onDownloadWifiOnlyChanged;
  final VoidCallback? onManageOfflinePacksTap;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_offline,
      children: [
        SettingItemTile(
          title: context.l10n.setting_manage_offline_packs,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: 'English \u2192 Vietnamese',
          showChevron: true,
          onTap: onManageOfflinePacksTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_download_wifi_only,
          isSwitch: true,
          switchValue: downloadWifiOnly,
          onSwitchChanged: onDownloadWifiOnlyChanged,
        ),
        SettingItemTile(
          title: context.l10n.setting_storage_used,
          // TODO: Hardcoded text, replace with dynamic data
          valueText: '1.2 GB',
          showChevron: false,
        ),
      ],
    );
  }
}

/// Section widget for Privacy settings.
class SettingPrivacySection extends StatelessWidget {
  const SettingPrivacySection({
    super.key,
    this.onTermsTap,
    this.onPrivacyTap,
    this.onRestorePurchaseTap,
    this.onFeedbackTap,
  });

  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
  final VoidCallback? onRestorePurchaseTap;
  final VoidCallback? onFeedbackTap;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_privacy,
      children: [
        SettingItemTile(
          title: context.l10n.setting_terms_of_service,
          showChevron: true,
          onTap: onTermsTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_privacy_policy,
          showChevron: true,
          onTap: onPrivacyTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_restore_purchase,
          showChevron: true,
          onTap: onRestorePurchaseTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_feedback,
          showChevron: true,
          onTap: onFeedbackTap,
        ),
      ],
    );
  }
}
