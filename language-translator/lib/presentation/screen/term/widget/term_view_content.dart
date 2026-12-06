import 'package:ai_language_translator/presentation/common/widget/common_app_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_webview.dart';
import 'package:ai_language_translator/presentation/screen/term/term_navigator.dart';
import 'package:ai_language_translator/utility/constant/link_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TermViewContent extends StatelessWidget {
  const TermViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: context.l10n.app_title,
        centerTitle: true,
        onBackPressed: () => context.read<TermNavigator>().goBack(),
        connectStatus: true,
      ),
      body: const CommonWebview(url: LinkConstants.termOfUse),
    );
  }
}
