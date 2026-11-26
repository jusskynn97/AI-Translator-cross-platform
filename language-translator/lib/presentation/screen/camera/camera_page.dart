import 'package:ai_language_translator/presentation/screen/camera/camera_navigator.dart';
import 'package:ai_language_translator/presentation/screen/camera/view_model/camera_view_model.dart';
import 'package:ai_language_translator/presentation/screen/camera/widget/camera_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

/// Root page for the camera translation feature.
class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CameraViewModel>(
          create: (_) => GetIt.I<CameraViewModel>(),
        ),
        RepositoryProvider<CameraNavigator>(
          create: (_) => GetIt.I<CameraNavigator>(),
        ),
      ],
      child: const CameraViewContent(),
    );
  }
}
