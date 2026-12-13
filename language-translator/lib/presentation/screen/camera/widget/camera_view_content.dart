import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:ai_language_translator/presentation/common/widget/camera_permission_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_mobile_layout.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_tablet_layout.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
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
  /// Registers app lifecycle observer and triggers initial permission check.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Check camera permission after first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CameraViewModel>().add(
          const CameraInitialPermissionChecked(),
        );
      }
    });
  }

  /// Unregisters lifecycle observer.
  @override
  void dispose() {
    debugPrint('[CameraViewContent] dispose() called → removing observer');
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Handles app pause and resume lifecycle transitions.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final viewModel = context.read<CameraViewModel>();
    debugPrint('[CameraViewContent] didChangeAppLifecycleState: $state');

    // Pause camera when app enters background or inactive state
    if (state == .inactive || state == .paused || state == .hidden) {
      viewModel.add(const CameraPaused());
    } else if (state == .resumed) {
      // Re-check permission and resume camera when app returns to foreground
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      debugPrint(
        '[CameraViewContent] App resumed | isCurrentRoute: $isCurrentRoute',
      );
      if (isCurrentRoute) {
        viewModel.add(const CameraPermissionCheckedAndInit());
      }
    }
  }

  /// Builds the responsive camera layout and listens for permission prompts.
  @override
  Widget build(BuildContext context) {
    return BlocListener<CameraViewModel, CameraState>(
      listenWhen: (previous, current) =>
          (!previous.showPermissionPrompt && current.showPermissionPrompt) ||
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null),
      listener: (context, state) {
        if (state.showPermissionPrompt) _showPermissionDialog(context);
        if (state.errorMessage case final message?) {
          ToastUtility.show(context, message, isErrorMessage: true);
        }
      },
      child: ResponsiveBuilder(
        xs: (_) => const CameraMobileLayout(),
        md: (_) => const CameraTabletLayout(),
      ),
    );
  }

  /// Displays the modal dialog prompting user to grant camera permissions in settings.
  Future<void> _showPermissionDialog(BuildContext context) async {
    final viewModel = context.read<CameraViewModel>();
    await DialogUtility.showGeneralModal(
      context: context,
      cornerRadius: 24,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 250),
      child: CameraPermissionDialogContent(
        onYes: () async {
          Navigator.of(context, rootNavigator: true).pop();
          viewModel.add(const CameraSettingsOpened());
        },
        onCancel: () {
          Navigator.of(context, rootNavigator: true).pop();
          viewModel.add(const CameraPermissionDeclined());
        },
      ),
    );
    if (mounted) {
      viewModel.add(const CameraPermissionPromptDismissed());
    }
  }
}
