import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_webview.dart';
import 'package:ai_language_translator/presentation/screen/privacy/privacy_navigator.dart';
import 'package:ai_language_translator/utility/constant/link_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PrivacyViewContent extends StatelessWidget {
  const PrivacyViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        centerTitle: true,
        onBackPressed: () => context.read<PrivacyNavigator>().goBack(),
        connectStatus: true,
      ),
      body: const CommonWebview(url: LinkConstants.privacyPolicy),
    );
  }
}
