import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/network/utility/constant/network_error_message_constant.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/home/widget/home_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeViewContent extends StatelessWidget {
  const HomeViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TranslationViewModel, TranslationState>(
      listenWhen: (previous, current) =>
          current.isFailure &&
          (previous.status != current.status ||
              previous.errorMessage != current.errorMessage),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ?? NetworkErrorMessageConstant.commonError,
            ),
          ),
        );
      },
      child: GestureDetector(
        behavior: .translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: ResponsiveBuilder(
          xs: (_) => const HomeMobileLayout(),
          md: (_) => const HomeTabletLayout(),
        ),
      ),
    );
  }
}
