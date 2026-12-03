import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceButton extends StatelessWidget {
  const VoiceButton({super.key, required this.isListening});

  final bool isListening;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsPalette.transparent,
      shape: const CircleBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: () async {
          if (isListening) {
            final transcript = await context
                .read<VoiceViewModel>()
                .stopListening();
            if (context.mounted && transcript.trim().isNotEmpty) {
              context.read<TranslationViewModel>().translate(transcript.trim());
            }
          } else {
            final sourceLanguage = context
                .read<TranslationViewModel>()
                .state
                .sourceLanguage;
            context.read<VoiceViewModel>().startListening(
              sourceLanguage: sourceLanguage,
            );
          }
        },
        highlightColor: AppColorsPalette.white.withValues(alpha: 0.4),
        splashColor: AppColorsPalette.white.withValues(alpha: 0.2),
        child: Ink(
          decoration: BoxDecoration(
            shape: .circle,
            color: AppColorsPalette.white.withValues(alpha: 0.98),
            gradient: const LinearGradient(
              begin: .topLeft,
              end: .bottomRight,
              colors: [AppColorsPalette.indigo700, AppColorsPalette.blue500],
            ),
          ),
          width: context.w(96),
          height: context.h(96),
          child: Padding(
            padding: context.edgeInsets(all: 32),
            child: Image.asset(AssetConstant.icon.micWhite),
          ),
        ),
      ),
    );
  }
}
