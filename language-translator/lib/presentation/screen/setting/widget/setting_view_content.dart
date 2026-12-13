import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_item_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class SettingViewContent extends StatelessWidget {
  const SettingViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const .symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              context.l10n.setting_title,
              style: AppTypography.bold.copyWith(
                fontSize: 28,
                color: AppColorsPalette.slate900,
              ),
            ),
            const SizedBox(height: 24),
            const PremiumDemoTile(),
            const SizedBox(height: 12),
            ResponsiveBuilder(
              xs: (_) => const SettingMobileLayout(),
              md: (_) => const SettingTabletLayout(),
            ),
          ],
        ),
      ),
    );
  }
}

class PremiumDemoTile extends StatelessWidget {
  const PremiumDemoTile({super.key});

  @override
  Widget build(BuildContext context) {
    final enabled = context.select((GlobalViewModel model) => model.isPro);
    return SettingItemTile(
      title: 'Premium demo',
      isSwitch: true,
      switchValue: enabled,
      onSwitchChanged: (value) async {
        if (!await context.read<GlobalViewModel>().setDemoPremium(value) &&
            context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save Premium setting.')),
          );
        }
      },
    );
  }
}
