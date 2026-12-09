import 'package:ai_language_translator/application/view_model/global_view_model.dart';
import 'package:ai_language_translator/presentation/common/widget/common_button.dart';
import 'package:ai_language_translator/presentation/common/widget/pro_feature_dialog_content.dart';
import 'package:ai_language_translator/presentation/screen/documentation/documentation_navigator.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/document_selection_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/dialog_utility.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DocumentationUploadPanel extends StatelessWidget {
  const DocumentationUploadPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: .infinity,
      decoration: BoxDecoration(
        color: AppColorsPalette.white,
        borderRadius: .circular(16),
        border: .all(color: AppColorsPalette.gray250, width: 1),
      ),
      child: Padding(
        padding: const .all(24),
        child: Column(
          mainAxisSize: .min,
          children: [
            // Document icon
            Container(
              width: context.w(80),
              height: context.h(80),
              decoration: const BoxDecoration(
                color: AppColorsPalette.lavender50,
                shape: .circle,
              ),
              child: Center(
                child: Image.asset(
                  AssetConstant.icon.document,
                  height: context.h(21),
                  fit: .contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              context.l10n.documentation_title,
              style: AppTypography.semiBold.copyWith(
                fontSize: context.lp(20, tablet: 22),
                height: 28 / 20,
                color: AppColorsPalette.slate900,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 8),
            // Description
            Text(
              context.l10n.documentation_description,
              style: AppTypography.regular.copyWith(
                fontSize: context.lp(14, tablet: 16),
                height: 20 / 14,
                color: AppColorsPalette.gray850,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 24),

            // Upload button
            CommonButton.filled(
              text: context.l10n.documentation_choose_file,
              onPressed: () {
                final isPro = context.read<GlobalViewModel>().isPro;
                if (!isPro) {
                  DialogUtility.showGeneralModal(
                    context: context,
                    cornerRadius: 24,
                    barrierDismissible: true,
                    transitionDuration: const Duration(milliseconds: 250),
                    child: ProFeatureDialogContent(
                      onUpgrade: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        context
                            .read<DocumentationNavigator>()
                            .goToPremiumUpgrade();
                      },
                      onCancel: () {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                    ),
                  );
                  return;
                }
                _handleChooseFile(context);
              },
            ),
            const SizedBox(height: 8),
            // Supported file types
            Text(
              context.l10n.documentation_supported,
              style: AppTypography.medium.copyWith(
                fontSize: context.lp(12, tablet: 14),
                height: 18 / 12,
                color: AppColorsPalette.gray600,
              ),
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleChooseFile(BuildContext context) async {
    try {
      final pickedFile = await context
          .read<DocumentationViewModel>()
          .pickDocument();
      if (pickedFile != null && context.mounted) {
        await DocumentSelectionBottomSheet.show(
          context: context,
          file: pickedFile,
          onPreview: () async {
            final shouldTranslate = await context
                .read<DocumentationNavigator>()
                .goToDocumentPreview(pickedFile);
            if (shouldTranslate == true && context.mounted) {
              context.read<DocumentationViewModel>().analyzingDocument(
                pickedFile,
              );
            }
          },
          onTranslate: () {
            context.read<DocumentationViewModel>().analyzingDocument(
              pickedFile,
            );
          },
          onChangeFile: () => _handleChooseFile(context),
        );
      }
    } on FileSizeLimitExceededException {
      if (context.mounted) {
        ToastUtility.show(
          context,
          context.l10n.documentation_file_size_limit_error,
          isErrorMessage: true,
        );
      }
    }
  }
}
