import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/screen/home/view_model/home_view_model.dart';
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
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    context.read<HomeViewModel>().onInputTextChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: .infinity,
      height: context.isTablet ? context.h(300) : context.h(200),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColorsPalette.white,
          borderRadius: .circular(16),
          border: .all(color: AppColorsPalette.gray250),
          boxShadow: [
            BoxShadow(
              blurRadius: 2,
              color: AppColorsPalette.black.withValues(alpha: 0.05),
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _textEditingController,
                onChanged: _onTextChanged,
                minLines: null,
                maxLines: null,
                textAlignVertical: .top,
                keyboardType: .multiline,
                cursorColor: AppColorsPalette.gray250,
                style: AppTypography.regular.copyWith(
                  fontSize: 16,
                  height: 1.5,
                ),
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
            Expanded(
              flex: 1,
              child: Container(
                padding: const .all(12),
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
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        _iconButton(
                          context: context,
                          onPressed: () {},
                          icon: AssetConstant.icon.micGray,
                        ),
                        _iconButton(
                          context: context,
                          onPressed: () {},
                          icon: AssetConstant.icon.camera,
                        ),
                      ],
                    ),
                    _iconButton(
                      context: context,
                      onPressed: () {},
                      icon: AssetConstant.icon.copyGray,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required String icon,
  }) {
    return CommonButton.outline(
      width: 30,
      height: 30,
      padding: .zero,
      borderColor: AppColorsPalette.transparent,
      borderWidth: 0,
      leadingIcon: Image.asset(
        icon,
        width: widget.isLandscape ? context.w(18) : context.w(16),
        height: widget.isLandscape ? context.h(20) : context.h(18),
        fit: .contain,
      ),
      onPressed: onPressed,
    );
  }
}
