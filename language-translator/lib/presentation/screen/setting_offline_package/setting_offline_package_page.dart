import 'package:ai_language_translator/presentation/screen/setting_offline_package/setting_offline_package_navigator.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/view_model/setting_offline_package_view_model.dart';
import 'package:ai_language_translator/presentation/screen/setting_offline_package/widget/setting_offline_package_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class SettingOfflinePackagePage extends StatelessWidget {
  const SettingOfflinePackagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingOfflinePackageViewModel>(
          create: (_) => GetIt.I<SettingOfflinePackageViewModel>(),
        ),
        RepositoryProvider<SettingOfflinePackageNavigator>(
          create: (_) => GetIt.I<SettingOfflinePackageNavigator>(),
        ),
      ],
      child: const SettingOfflinePackageViewContent(),
    );
  }
}
