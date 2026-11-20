import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:permission_handler/permission_handler.dart';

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
      _checkAndPromptPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cameraViewModel = context.read<CameraViewModel>();
    if (state == .resumed) {
      cameraViewModel.checkPermissionAndInit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      xs: (_) => const CameraMobileLayout(),
      md: (_) => const CameraTabletLayout(),
    );
  }

  Future<void> _checkAndPromptPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted || status.isLimited) {
      if (mounted) {
        context.read<CameraViewModel>().checkPermissionAndInit();
      }
    } else {
      if (mounted) {
        context.read<CameraViewModel>().showPermissionDialog(context);
      }
    }
  }
}
