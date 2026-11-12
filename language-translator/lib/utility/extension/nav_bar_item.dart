import 'dart:ui';

import 'package:ai_language_translator/domain/model/nav_bar_item.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';

extension NavBarItemExtension on NavBarItem {
  Color textColor(bool isActive) {
    if (isActive) return AppColorsPalette.white;
    if (branchIndex == 2) return AppColorsPalette.blue800;
    return AppColorsPalette.gray600;
  }
}
