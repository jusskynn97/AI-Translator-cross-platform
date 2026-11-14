import 'package:ai_language_translator/presentation/screen/setting_playback_speed/setting_playback_speed_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/view_model/setting_playback_speed_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_playback_speed/widget/setting_playback_speed_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SettingPlaybackSpeedPage extends StatelessWidget {
  const SettingPlaybackSpeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingPlaybackSpeedViewModel>(
          create: (_) => GetIt.I<SettingPlaybackSpeedViewModel>(),
        ),
        RepositoryProvider<SettingPlaybackSpeedNavigator>(
          create: (_) => GetIt.I<SettingPlaybackSpeedNavigator>(),
        ),
      ],
      child: const SettingPlaybackSpeedViewContent(),
    );
  }
}
