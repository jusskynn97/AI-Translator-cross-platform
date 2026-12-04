import 'package:ai_language_translator/presentation/screen/privacy/privacy_navigator.dart';
import 'package:ai_language_translator/presentation/screen/privacy/widget/privacy_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<PrivacyNavigator>(
      create: (_) => GetIt.I<PrivacyNavigator>(),
      child: const PrivacyViewContent(),
    );
  }
}
