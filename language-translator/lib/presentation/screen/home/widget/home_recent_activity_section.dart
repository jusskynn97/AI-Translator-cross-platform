import 'package:ai_language_translator/presentation/common/widget/recent_activity_section.dart';
import 'package:flutter/material.dart';

class HomeRecentActivitySection extends StatelessWidget {
  const HomeRecentActivitySection({super.key, this.isTablet = false});

  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return RecentActivitySection(isTablet: isTablet);
  }
}
