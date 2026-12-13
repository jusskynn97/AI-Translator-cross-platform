import 'package:ai_language_translator/local/data_source/history_local_data_source.dart';
import 'package:ai_language_translator/network/configuration/network_configuration.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/presentation/common/widget/clear_bottom_sheet_content.dart';
import 'package:ai_language_translator/presentation/screen/history/view_model/history_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_group_card.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_item_tile.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Section widget for Translation settings.
class SettingTranslationSection extends StatelessWidget {
  const SettingTranslationSection({
    super.key,
    required this.autoDetect,
    required this.languagePair,
    required this.askUncertain,
    required this.onAutoDetectChanged,
    required this.onAskUncertainChanged,
    this.onDefaultLanguagesTap,
    this.onLanguagesTap,
  });

  final bool autoDetect;
  final String languagePair;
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
          valueText: languagePair,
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
        if (NetworkConfiguration.apiUrl.isNotEmpty)
          SettingItemTile(
            title: 'History recovery code',
            showChevron: true,
            onTap: () => _showRecovery(context),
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
                  context.read<HistoryViewModel>().clearAll();
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _showRecovery(BuildContext context) async {
    final history = GetIt.I<HistoryLocalDataSource>();
    try {
      final code = await history.recoveryCode;
      if (!context.mounted) return;
      var input = '';
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('History recovery code'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Keep this code private. It can restore your synchronized history.',
              ),
              SelectableText(code),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Enter a saved code to restore',
                ),
                onChanged: (value) => input = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Copy code'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  await history.restore(input);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('History restored.')),
                    );
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Could not restore. Check your code, connection and pending history changes.',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Restore'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recovery code is unavailable.')),
        );
      }
    }
  }
}

/// Section widget for Speech & Audio settings.
class SettingSpeechAudioSection extends StatelessWidget {
  const SettingSpeechAudioSection({
    super.key,
    required this.voiceLabel,
    required this.speedLabel,
    this.onTranslationVoiceTap,
    this.onPlaybackSpeedTap,
  });

  final String? voiceLabel;
  final String? speedLabel;
  final VoidCallback? onTranslationVoiceTap;
  final VoidCallback? onPlaybackSpeedTap;

  @override
  Widget build(BuildContext context) {
    return SettingGroupCard(
      title: context.l10n.setting_section_speech_audio,
      children: [
        SettingItemTile(
          title: context.l10n.setting_translation_voice,
          valueText: voiceLabel,
          showChevron: true,
          onTap: onTranslationVoiceTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_playback_speed,
          valueText: speedLabel,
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
          showChevron: true,
          onTap: onManageOfflinePacksTap,
        ),
        SettingItemTile(
          title: context.l10n.setting_download_wifi_only,
          isSwitch: true,
          switchValue: downloadWifiOnly,
          onSwitchChanged: onDownloadWifiOnlyChanged,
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
    this.onFeedbackTap,
  });

  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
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
          title: context.l10n.setting_feedback,
          showChevron: true,
          onTap: onFeedbackTap,
        ),
      ],
    );
  }
}
