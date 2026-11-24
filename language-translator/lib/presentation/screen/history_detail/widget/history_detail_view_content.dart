import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HistoryDetailViewContent extends StatelessWidget {
  const HistoryDetailViewContent({super.key, required this.item});

  final HistoryItemModel item;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: AppColorsPalette.gray50,
        child: SingleChildScrollView(
          padding: context.edgeInsets(left: 20, top: 16, right: 20, bottom: 24),
          child: ResponsiveBuilder(
            xs: (_) => HistoryDetailMobileLayout(item: item),
            md: (_) => HistoryDetailTabletLayout(item: item),
          ),
        ),
      ),
    );
  }
}
