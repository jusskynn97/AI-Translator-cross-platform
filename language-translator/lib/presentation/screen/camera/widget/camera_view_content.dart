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

class _CameraViewContentState extends State<CameraViewContent> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CameraViewModel>().handleInitialCameraPermission(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<CameraViewModel>().disposeCamera();
        }
      },
      child: ResponsiveBuilder(
        xs: (_) => const CameraMobileLayout(),
        md: (_) => const CameraTabletLayout(),
      ),
    );
  }
}
