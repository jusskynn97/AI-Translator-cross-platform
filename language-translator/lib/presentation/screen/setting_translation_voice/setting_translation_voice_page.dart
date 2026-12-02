import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/setting_translation_voice_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/view_model/setting_translation_voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_translation_voice/widget/setting_translation_voice_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SettingTranslationVoicePage extends StatelessWidget {
  const SettingTranslationVoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingTranslationVoiceViewModel>(
          create: (context) {
            final globalState = context.read<TranslationViewModel>().state;
            return GetIt.I<SettingTranslationVoiceViewModel>(
              param1: globalState.sourceLanguage,
              param2: globalState.targetLanguage,
            );
          },
        ),
        RepositoryProvider<SettingTranslationVoiceNavigator>(
          create: (_) => GetIt.I<SettingTranslationVoiceNavigator>(),
        ),
      ],
      child: const SettingTranslationVoiceViewContent(),
    );
  }
}
