import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/voice_navigator.dart';
import 'package:ai_language_translator/presentation/screen/voice/widget/voice_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class VoicePage extends StatelessWidget {
  const VoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<VoiceViewModel>(
          create: (_) => GetIt.I<VoiceViewModel>(),
        ),
        RepositoryProvider<VoiceNavigator>(
          create: (_) => GetIt.I<VoiceNavigator>(),
        ),
      ],
      child: const VoiceViewContent(),
    );
  }
}
