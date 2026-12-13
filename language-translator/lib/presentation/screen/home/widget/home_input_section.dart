import 'package:ai_language_translator/application/router/router_endpoint.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:ai_language_translator/application/view_model/translation_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class HomeInputSection extends StatefulWidget {
  const HomeInputSection({
    super.key,
    this.initialText = '',
    this.isLandscape = false,
  });

  final String initialText;
  final bool isLandscape;

  @override
  State<HomeInputSection> createState() => _HomeInputSectionState();
}

class _HomeInputSectionState extends State<HomeInputSection> {
  late final TextEditingController _textEditingController;

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController(text: widget.initialText);
  }

  @override
  void didUpdateWidget(covariant HomeInputSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialText != oldWidget.initialText &&
        widget.initialText != _textEditingController.text) {
      _textEditingController.text = widget.initialText;
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    context.read<TranslationViewModel>().onInputTextChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: .infinity,
          height: context.h(200),
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: const .vertical(top: .circular(16)),
            border: const Border(
              left: BorderSide(color: AppColorsPalette.gray250),
              right: BorderSide(color: AppColorsPalette.gray250),
              top: BorderSide(color: AppColorsPalette.gray250),
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 2,
                color: AppColorsPalette.black.withValues(alpha: 0.05),
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: TextField(
            controller: _textEditingController,
            onChanged: _onTextChanged,
            minLines: null,
            maxLines: null,
            textAlignVertical: .top,
            keyboardType: .multiline,
            style: AppTypography.regular.copyWith(fontSize: 16, height: 1.5),
            decoration: InputDecoration(
              contentPadding: const .all(16),
              isCollapsed: true,
              border: .none,
              hintText: context.l10n.home_hint_tap_to_type,
              hintStyle: AppTypography.regular.copyWith(
                fontSize: context.isTablet ? 20 : 16,
                height: 1.5,
                color: AppColorsPalette.lavender300,
              ),
            ),
          ),
        ),
        Container(
          padding: const .symmetric(horizontal: 16.0, vertical: 14),
          decoration: const BoxDecoration(
            color: AppColorsPalette.blue50,
            borderRadius: .only(
              bottomLeft: .circular(16),
              bottomRight: .circular(16),
            ),
            border: Border(
              bottom: BorderSide(color: AppColorsPalette.gray250),
              left: BorderSide(color: AppColorsPalette.gray250),
              right: BorderSide(color: AppColorsPalette.gray250),
            ),
          ),
          child: Row(
            spacing: 8,
            children: [
              CommonButton.outline(
                width: 30,
                height: 30,
                padding: .zero,
                borderColor: AppColorsPalette.transparent,
                borderWidth: 0,
                leadingIcon: Image.asset(
                  AssetConstant.icon.micGray,
                  width: 14,
                  height: 18,
                ),
                onPressed: () => context.goNamed(RouterEndpoint.voice.name),
              ),
              const Spacer(),
              CommonButton.outline(
                width: 30,
                height: 30,
                padding: .zero,
                borderColor: AppColorsPalette.transparent,
                borderWidth: 0,
                leadingIcon: Image.asset(
                  AssetConstant.icon.copyGray,
                  width: 14,
                  height: 18,
                ),
                onPressed: () {
                  final text = _textEditingController.text;
                  if (text.trim().isNotEmpty) {
                    Clipboard.setData(ClipboardData(text: text));
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
