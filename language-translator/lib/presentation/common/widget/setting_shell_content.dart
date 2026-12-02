import 'package:ai_language_translator/application/router/router_key.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SettingShellContent extends StatelessWidget {
  const SettingShellContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        onBackPressed: () {
          context.read<GlobalViewModel>().showInterstitialAd(
            onDismiss: () {
              if (RouterKey.settingNavigatorKey.currentState?.canPop() ??
                  false) {
                RouterKey.settingNavigatorKey.currentState!.pop();
              } else {
                GetIt.I<SettingNavigator>().goBack();
              }
            },
          );
        },
      ),
      body: child,
    );
  }
}
