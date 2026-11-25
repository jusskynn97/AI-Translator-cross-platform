import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class CameraViewContent extends StatefulWidget {
  const CameraViewContent({super.key});

  @override
  State<CameraViewContent> createState() => _CameraViewContentState();
}

class _CameraViewContentState extends State<CameraViewContent>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CameraViewModel>().handleInitialCameraPermission(context);
      }
    });
  }

  @override
  void dispose() {
    debugPrint('[CameraViewContent] dispose() called → removing observer');
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final viewModel = context.read<CameraViewModel>();
    debugPrint('[CameraViewContent] didChangeAppLifecycleState: $state');

    if (state == .inactive || state == .paused || state == .hidden) {
      viewModel.onAppPaused();
    } else if (state == .resumed) {
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      debugPrint(
        '[CameraViewContent] App resumed | isCurrentRoute: $isCurrentRoute',
      );
      if (isCurrentRoute) {
        viewModel.onAppResumed();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      xs: (_) => const CameraMobileLayout(),
      md: (_) => const CameraTabletLayout(),
    );
  }
}
