import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/setting_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting/view_model/setting_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting/widget/setting_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SettingNavigator>(
      create: (_) => GetIt.I<SettingNavigator>(),
      child: BlocProvider<SettingViewModel>(
        create: (context) => GetIt.I<SettingViewModel>(
          param1: context.read<TranslationViewModel>().state.targetLanguage,
        ),
        child: const SettingViewContent(),
      ),
    );
  }
}
