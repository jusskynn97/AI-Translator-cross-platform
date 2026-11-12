import 'package:flutter/material.dart';

class NavBarItem {
  NavBarItem({
    required this.branchIndex,
    required this.inactiveIcon,
    required this.activeIcon,
    required this.labelBuilder,
  });

  final int branchIndex;
  final String inactiveIcon;
  final String activeIcon;
  final String Function(BuildContext) labelBuilder;
}
