import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/clickable_text.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/language_type.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class TextInputPanel extends StatefulWidget {
  const TextInputPanel({
    super.key,
    required this.languageType,
    this.text,
    this.onChanged,
    this.onTap,
    this.onClear,
    this.onReport,
    this.enabled,
    this.isLoading = false,
  });

  final LanguageType languageType;
  final String? text;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final VoidCallback? onReport;
  final bool? enabled;
  final bool isLoading;

  @override
  State<TextInputPanel> createState() => _TextInputPanelState();
}

class _TextInputPanelState extends State<TextInputPanel> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void didUpdateWidget(covariant TextInputPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text && widget.text != _controller.text) {
      _controller.text = widget.text ?? '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSource = widget.languageType == .source;
    final translationState = context.watch<TranslationViewModel>().state;
    final languageName = isSource
        ? (translationState.sourceLanguage?.displayName ??
              context.l10n.auto_detect)
        : translationState.targetLanguage.displayName;

    final double maxFieldHeight = context.lp(
      context.h(200),
      tablet: context.h(200),
      smallMobile: context.h(150),
    );

    return Container(
      width: .infinity,
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          Padding(
            padding: const .symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              crossAxisAlignment: .center,
              children: [
                Padding(
                  padding: const .only(top: 14, bottom: 6),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Text(
                        languageName.toUpperCase(),
                        style: AppTypography.semiBold.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          wordSpacing: 0.6,
                          color: AppColorsPalette.gray850,
                        ),
                      ),
                      if (!isSource && widget.isLoading) ...[
                        const SizedBox(width: 8),
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: AppColorsPalette.blue800,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSource)
                  ClickableText(
                    onTap: widget.onClear ?? () {},
                    text: context.l10n.clear,
                    style: AppTypography.regular.copyWith(
                      fontSize: 14,
                      height: 16 / 14,
                      color: AppColorsPalette.blue800,
                    ),
                    hitPadding: const .only(top: 14, bottom: 6, left: 20),
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
          Padding(
            padding: const .symmetric(horizontal: 16.0, vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxFieldHeight),
              child: GestureDetector(
                onTap: () {
                  widget.onTap?.call();
                },
                child: Container(
                  padding: const .all(16),
                  decoration: BoxDecoration(
                    color: isSource
                        ? AppColorsPalette.gray100
                        : AppColorsPalette.blue50,
                    borderRadius: .circular(8),
                  ),
                  child: TextField(
                    controller: _controller,
                    onChanged: widget.onChanged,
                    maxLines: null,
                    textAlignVertical: .top,
                    scrollPhysics: const ClampingScrollPhysics(),
                    readOnly: !isSource,
                    style: AppTypography.regular.copyWith(
                      fontSize: 16,
                      height: 24 / 16,
                      color: isSource
                          ? AppColorsPalette.slate700
                          : AppColorsPalette.blue900,
                    ),
                    decoration: InputDecoration(
                      hintText: context.l10n.type_something,
                      hintStyle: AppTypography.regular.copyWith(
                        fontSize: 16,
                        height: 24 / 16,
                        color: AppColorsPalette.gray500,
                      ),
                      border: .none,
                      isCollapsed: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const .symmetric(horizontal: 16.0, vertical: 14),
            child: Row(
              spacing: 8,
              mainAxisAlignment: isSource ? .end : .start,
              children: !isSource
                  ? [
                      CommonButton.outline(
                        width: 30,
                        height: 30,
                        padding: .zero,
                        borderColor: AppColorsPalette.transparent,
                        borderWidth: 0,
                        leadingIcon: Image.asset(
                          AssetConstant.icon.copyBlue,
                          width: 14,
                        ),
                        onPressed: _controller.text.trim().isEmpty
                            ? null
                            : () => Clipboard.setData(
                                ClipboardData(text: _controller.text),
                              ),
                      ),

                      _SoundButton(
                        languageType: widget.languageType,
                        text: widget.text,
                        iconAsset: AssetConstant.icon.soundBlue,
                        indicatorColor: AppColorsPalette.blue800,
                      ),
                      const Spacer(),
                      if (widget.onReport != null)
                        IconButton(
                          tooltip: 'Report translation',
                          icon: Image.asset(
                            AssetConstant.icon.threeDotBlue,
                            width: 3,
                          ),
                          onPressed: widget.onReport,
                        ),
                    ]
                  : [
                      CommonButton.outline(
                        width: 30,
                        height: 30,
                        padding: .zero,
                        borderColor: AppColorsPalette.transparent,
                        borderWidth: 0,
                        leadingIcon: Image.asset(
                          AssetConstant.icon.copyGray,
                          width: 14,
                        ),
                        onPressed: _controller.text.trim().isEmpty
                            ? null
                            : () => Clipboard.setData(
                                ClipboardData(text: _controller.text),
                              ),
                      ),

                      _SoundButton(
                        languageType: widget.languageType,
                        text: widget.text,
                        iconAsset: AssetConstant.icon.soundGray,
                        indicatorColor: AppColorsPalette.gray500,
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Speaker button that plays [text] aloud through [TranslationViewModel], which is
/// the only thing here that talks to the TTS service.
class _SoundButton extends StatelessWidget {
  const _SoundButton({
    required this.languageType,
    required this.text,
    required this.iconAsset,
    required this.indicatorColor,
  });

  final LanguageType languageType;
  final String? text;
  final String iconAsset;
  final Color indicatorColor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TranslationViewModel, TranslationState>(
      buildWhen: (previous, current) =>
          previous.isSpeaking(languageType) != current.isSpeaking(languageType),
      builder: (context, state) {
        final isSpeaking = state.isSpeaking(languageType);
        return CommonButton.outline(
          width: 30,
          height: 30,
          padding: .zero,
          borderColor: AppColorsPalette.transparent,
          borderWidth: 0,
          leadingIcon: isSpeaking
              ? SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: indicatorColor,
                  ),
                )
              : Image.asset(iconAsset, width: 15),
          onPressed: () => context.read<TranslationViewModel>().toggleSpeak(
            text,
            languageType,
          ),
        );
      },
    );
  }
}
