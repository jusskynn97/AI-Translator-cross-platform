import 'package:ai_language_translator/presentation/screen/feedback/feedback_navigator.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_state.dart';
import 'package:ai_language_translator/presentation/screen/feedback/view_model/feedback_view_model.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/feedback/widget/feedback_tablet_layout.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/service/connectivity_service/connectivity_service.dart';
import 'package:get_it/get_it.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class FeedbackViewContent extends StatelessWidget {
  const FeedbackViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackViewModel, FeedbackState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _listenSideEffect,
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

  Future<void> _listenSideEffect(
    BuildContext context,
    FeedbackState state,
  ) async {
    if (state.status == .success) {
      ToastUtility.show(context, context.l10n.feedback_success);
      context.read<FeedbackNavigator>().goToBack();
    } else if (state.status == .failure) {
      final isOnline = await GetIt.instance<ConnectivityService>().isOnline;
      if (!context.mounted) return;
      final message = isOnline
          ? context.l10n.something_went_wrong
          : context.l10n.no_internet_connection;
      ToastUtility.show(context, message, isErrorMessage: true);
    }
  }
}
