import 'package:ai_language_translator/presentation/screen/voice/widget/voice_footer.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_header.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_transcript_panel.dart';
import 'package:flutter/material.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceViewContent extends StatelessWidget {
  const VoiceViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    final isLanscape = MediaQuery.orientationOf(context) == .landscape;

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: context.edgeInsets(
          horizontal: context.lp(20, tablet: isLanscape ? 50 : 20),
          vertical: 24,
        ),
        child: Column(
          crossAxisAlignment: .center,
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    const VoiceHeader(),
                    SizedBox(height: context.h(16)),
                    const VoiceTranscriptPanel(),
                  ],
                ),
              ),
            ),

            SizedBox(height: context.h(16)),

            const VoiceFooter(),
          ],
        ),
      ),
    );
  }
}
