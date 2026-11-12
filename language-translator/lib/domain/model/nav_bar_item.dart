import 'package:flutter/material.dart';

class NavBarItem {
  NavBarItem({
    required this.branchIndex,
    required this.inactiveIcon,
    String? inactiveIconNavRail,
    required this.activeIcon,
    required this.labelBuilder,
  }) : inactiveIconNavRail = inactiveIconNavRail ?? inactiveIcon;

  final int branchIndex;
  final String inactiveIcon;
  final String inactiveIconNavRail;
  final String activeIcon;
  final String Function(BuildContext) labelBuilder;
}
