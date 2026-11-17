import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:flutter/material.dart';

class SettingGroupCard extends StatelessWidget {
  const SettingGroupCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.semiBold.copyWith(
              fontSize: 12,
              color: AppColorsPalette.gray600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: .circular(16),
            border: .all(color: AppColorsPalette.gray200, width: 1),
          ),
          clipBehavior: .antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColorsPalette.gray100,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
