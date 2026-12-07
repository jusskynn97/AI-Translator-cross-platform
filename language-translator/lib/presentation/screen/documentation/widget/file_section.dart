import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/screen/documentation/documentation_navigator.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_state.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/document_selection_bottom_sheet.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:ai_language_translator/utility/extension/document_file.dart';
import 'package:ai_language_translator/utility/toast_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class FileSection extends StatelessWidget {
  const FileSection({super.key, this.isSuccess = false});
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      DocumentationViewModel,
      DocumentationState,
      DocumentFile?
    >(
      selector: (state) => state.selectedFile,
      builder: (context, selectedFile) {
        if (selectedFile == null) {
          return const SizedBox.shrink();
        }

        return Container(
          width: .infinity,
          decoration: BoxDecoration(
            color: AppColorsPalette.white,
            borderRadius: .circular(16),
            border: .all(color: AppColorsPalette.gray250, width: 1),
          ),
          child: Padding(
            padding: const .all(17),
            child: Row(
              spacing: 16,
              mainAxisAlignment: .spaceBetween,
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: .circular(12),
                    onTap: () => _handlePreviewFile(context, selectedFile),
                    child: Row(
                      spacing: 16,
                      children: [
                        SizedBox.square(
                          dimension: context.r(42),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColorsPalette.lavender50,
                              borderRadius: .all(.circular(12)),
                            ),
                            child: Center(
                              child: Image.asset(
                                AssetConstant.icon.document,
                                height: context.h(15),
                                width: context.w(18),
                                fit: .contain,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              if (isSuccess)
                                FittedBox(
                                  fit: .scaleDown,
                                  child: Text(
                                    context.l10n.documentation_original,
                                    style: AppTypography.bold.copyWith(
                                      fontSize: context.lp(
                                        12,
                                        tablet: 14,
                                        smallMobile: 10,
                                      ),
                                      height: 16 / 12,
                                      color: AppColorsPalette.lavender300,
                                    ),
                                  ),
                                ),
                              FittedBox(
                                fit: .scaleDown,
                                alignment: .centerLeft,
                                child: Text(
                                  selectedFile.name,
                                  style: AppTypography.semiBold.copyWith(
                                    fontSize: context.lp(
                                      16,
                                      tablet: 18,
                                      smallMobile: 14,
                                    ),
                                    height: 24 / 16,
                                    color: AppColorsPalette.slate900,
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: .scaleDown,
                                child: Text(
                                  selectedFile.summaryDescription,
                                  style: AppTypography.semiBold.copyWith(
                                    fontSize: context.lp(
                                      12,
                                      tablet: 14,
                                      smallMobile: 10,
                                    ),
                                    height: 16 / 12,
                                    color: AppColorsPalette.gray600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                InkWell(
                  borderRadius: .circular(12),
                  onTap: () => _handleRePickFile(context),
                  child: RSizedBox.square(
                    dimension: 42,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColorsPalette.lavender50,
                        borderRadius: .all(.circular(12)),
                      ),
                      child: Center(
                        child: Image.asset(
                          isSuccess
                              ? AssetConstant.icon.reload
                              : AssetConstant.icon.pencil,
                          height: context.h(15),
                          fit: .contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleRePickFile(BuildContext context) async {
    try {
      final pickedFile = await context
          .read<DocumentationViewModel>()
          .pickDocument();
      if (pickedFile != null && context.mounted) {
        await DocumentSelectionBottomSheet.show(
          context: context,
          file: pickedFile,
          onPreview: () {
            context.read<DocumentationNavigator>().goToDocumentPreview(
              pickedFile,
            );
          },
          onTranslate: () {
            context.read<DocumentationViewModel>().analyzingDocument(
              pickedFile,
            );
          },
          onChangeFile: () => _handleRePickFile(context),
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

  void _handlePreviewFile(BuildContext context, DocumentFile? file) {
    if (file == null) return;
    context.read<DocumentationNavigator>().goToDocumentPreview(file);
  }
}
