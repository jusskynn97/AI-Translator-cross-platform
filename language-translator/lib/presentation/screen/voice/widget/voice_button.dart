import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/voice/view_model/voice_view_model.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class VoiceButton extends StatelessWidget {
  const VoiceButton({super.key, required this.isListening, this.onTap});

  final bool isListening;
  final VoidCallback? onTap;

  static Future<void> toggle(BuildContext context) async {
    final voice = context.read<VoiceViewModel>();
    final translation = context.read<TranslationViewModel>();
    if (voice.state.isListening) {
      voice.stopListening();
      return;
    }
    translation.clearInputText();
    final transcript = await voice.startListening(
      sourceLanguage: translation.state.sourceLanguage,
    );
    if (!voice.isClosed && transcript != null && transcript.text.isNotEmpty) {
      await translation.translate(
        transcript.text,
        sourceLanguage: transcript.language,
        offlineOnly: transcript.offline,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsPalette.transparent,
      shape: const CircleBorder(),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: onTap ?? () => toggle(context),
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
            child: isListening
                ? const Icon(Icons.stop_rounded, color: Colors.white)
                : Image.asset(AssetConstant.icon.micWhite),
          ),
        ),
      ),
    );
  }
}
