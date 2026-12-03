import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_tablet_layout.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceViewContent extends StatelessWidget {
  const VoiceViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<VoiceViewModel, VoiceState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ToastUtility.show(context, state.errorMessage!, isErrorMessage: true);
        }
      },
      child: ResponsiveBuilder(
        xs: (_) => const VoiceMobileLayout(),
        md: (_) => const VoiceTabletLayout(),
      ),
    );
  }
}
