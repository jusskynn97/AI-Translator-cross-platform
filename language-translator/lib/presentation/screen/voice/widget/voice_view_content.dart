import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_state.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_tablet_layout.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceViewContent extends StatefulWidget {
  const VoiceViewContent({super.key});

  @override
  State<VoiceViewContent> createState() => _VoiceViewContentState();
}

class _VoiceViewContentState extends State<VoiceViewContent> {
  late final AppLifecycleListener _lifecycle;
  late final VoiceViewModel _voice;

  @override
  void initState() {
    super.initState();
    _voice = context.read<VoiceViewModel>();
    _lifecycle = AppLifecycleListener(onHide: _voice.cancelListening);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) _voice.cancelListening();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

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
