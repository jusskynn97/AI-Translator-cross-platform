import 'package:ai_language_translator/presentation/screen/premium_upgrade/premium_upgrade_navigator.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/view_model/premium_upgrade_view_model.dart';
import 'package:ai_language_translator/presentation/screen/premium_upgrade/widget/premium_upgrade_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class PremiumUpgradePage extends StatelessWidget {
  const PremiumUpgradePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PremiumUpgradeViewModel>(
          create: (_) => GetIt.I<PremiumUpgradeViewModel>(),
        ),
        RepositoryProvider<PremiumUpgradeNavigator>(
          create: (_) => GetIt.I<PremiumUpgradeNavigator>(),
        ),
      ],
      child: const PremiumUpgradeViewContent(),
    );
  }
}
