import 'package:ai_language_translator/presentation/screen/feedback/feedback_navigator.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class FeedbackViewContent extends StatelessWidget {
  const FeedbackViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackViewModel, FeedbackState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == .success) {
          context.read<FeedbackNavigator>().goToBack();
        }
      },
      child: SafeArea(
        bottom: false,
        child: Container(
          color: AppColorsPalette.gray50,
          child: SingleChildScrollView(
            padding: const .only(left: 20, top: 24, right: 20, bottom: 0),
            child: ResponsiveBuilder(
              xs: (_) => const FeedbackMobileLayout(),
              md: (_) => const FeedbackTabletLayout(),
            ),
          ),
        ),
      ),
    );
  }
}
