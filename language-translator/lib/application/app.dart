import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/l10n/app_localizations.dart';
import 'package:ai_language_translator/presentation/theme/app_theme.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      autoRebuild: false,
      child: BlocProvider(
        create: (_) => GetIt.instance<GlobalViewModel>(),
        child: BlocBuilder<GlobalViewModel, GlobalViewModelState>(
          buildWhen: (previous, current) => previous.locale != current.locale,
          builder: (context, state) {
            return MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: GetIt.instance<GoRouter>(),
              locale: state.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
  }
}
