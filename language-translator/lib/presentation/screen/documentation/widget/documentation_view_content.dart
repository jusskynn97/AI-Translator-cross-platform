import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DocumentationViewContent extends StatelessWidget {
  const DocumentationViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ResponsiveBuilder(
        xs: (_) => const DocumentationMobileLayout(),
        md: (_) => const DocumentationTabletLayout(),
      ),
    );
  }
}
