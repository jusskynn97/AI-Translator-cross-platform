import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/domain/model/advertisement.dart';
import 'package:ai_language_translator/presentation/common/widget/advertisement_dialog.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/main_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/main/widget/main_tablet_layout.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/helper/helper.dart';

class MainViewContent extends StatefulWidget {
  const MainViewContent({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainViewContent> createState() => _MainViewContentState();
}

class _MainViewContentState extends State<MainViewContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GlobalViewModel>().loadCrossPromotionAd();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GlobalViewModel, GlobalViewModelState>(
      listenWhen: (previous, current) =>
          previous.advertisement != current.advertisement &&
          current.advertisement != null &&
          !current.isPro,
      listener: (context, state) =>
          _showAdDialog(context, state.advertisement!),
      child: ResponsiveBuilder(
        xs: (_) => MainMobileLayout(navigationShell: widget.navigationShell),
        md: (_) => MainTabletLayout(navigationShell: widget.navigationShell),
      ),
    );
  }

  Future<void> _showAdDialog(
    BuildContext context,
    Advertisement advertisement,
  ) async {
    await DialogUtility.showGeneralModal(
      context: context,
      isTransparent: true,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 250),
      child: AdvertisementDialog(
        advertisement: advertisement,
        onAction: (event, ad) => _onAdAction(context, event, ad),
      ),
    );
    if (context.mounted) {
      context.read<GlobalViewModel>().clearAdvertisement();
    }
  }

  void _onAdAction(
    BuildContext context,
    AdEvent event,
    Advertisement advertisement,
  ) {
    context.read<GlobalViewModel>().sendAdEvent(
      targetAppId: advertisement.appId,
      event: event,
    );
    if (event == AdEvent.click && advertisement.storeUrl.isNotEmpty) {
      Helper.openUrl(advertisement.storeUrl);
    }
  }
}
