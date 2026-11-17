import 'package:ai_language_translator/presentation/common/widget/recent_activity_section.dart';
import 'package:flutter/material.dart';

class HomeRecentActivitySection extends StatelessWidget {
  const HomeRecentActivitySection({
    super.key,
    this.isLandscape = false,
    this.isTablet = false,
  });

  final bool isLandscape;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return RecentActivitySection(isTablet: isTablet);
  }
}
