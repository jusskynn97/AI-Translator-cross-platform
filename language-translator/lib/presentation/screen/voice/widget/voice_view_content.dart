import 'package:ai_language_translator/presentation/screen/voice/widget/voice_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceViewContent extends StatelessWidget {
  const VoiceViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      xs: (_) => const VoiceMobileLayout(),
      md: (_) => const VoiceTabletLayout(),
    );
  }
}
