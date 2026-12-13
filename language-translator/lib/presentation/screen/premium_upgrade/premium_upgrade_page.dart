import 'package:ai_language_translator/presentation/screen/setting/widget/setting_group_card.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_view_content.dart';
import 'package:flutter/material.dart';

class PremiumUpgradePage extends StatelessWidget {
  const PremiumUpgradePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: SettingGroupCard(
            title: 'DOCUMENT TRANSLATION',
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text('Translate text in PDF, DOCX and TXT files.'),
              ),
              PremiumDemoTile(),
            ],
          ),
        ),
      ),
    );
  }
}
