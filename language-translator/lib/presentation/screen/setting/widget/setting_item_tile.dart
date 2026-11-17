import 'package:ai_language_translator/presentation/common/widget/common_switch.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:flutter/material.dart';

class SettingItemTile extends StatelessWidget {
  const SettingItemTile({
    super.key,
    required this.title,
    this.valueText,
    this.valueWidget,
    this.isSwitch = false,
    this.switchValue = false,
    this.onSwitchChanged,
    this.onTap,
    this.isDestructive = false,
    this.showChevron = false,
  });

  final String title;
  final String? valueText;
  final Widget? valueWidget;
  final bool isSwitch;
  final bool switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;
  final bool isDestructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSwitch ? () => onSwitchChanged?.call(!switchValue) : onTap,
      behavior: .opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 57),
        child: Padding(
          padding: const .symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.medium.copyWith(
                    fontSize: 15,
                    color: isDestructive
                        ? AppColorsPalette.red600
                        : AppColorsPalette.slate900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (isSwitch) ...[
                CommonSwitch(value: switchValue, onChanged: onSwitchChanged),
              ] else if (valueWidget != null) ...[
                valueWidget!,
              ] else ...[
                if (valueText != null)
                  Text(
                    valueText!,
                    style: AppTypography.regular.copyWith(
                      fontSize: 14,
                      color: AppColorsPalette.gray600,
                    ),
                  ),
                if (showChevron) ...[
                  if (valueText != null) const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColorsPalette.gray400,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
