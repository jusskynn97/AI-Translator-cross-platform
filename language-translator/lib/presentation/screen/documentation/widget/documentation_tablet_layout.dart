import 'package:ai_language_translator/presentation/animation/analyzing_loading_animation.dart';
import 'package:ai_language_translator/presentation/common/widget/change_language_bar.dart';
import 'package:ai_language_translator/presentation/common/widget/common_floating_action_button.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_state.dart';
import 'package:ai_language_translator/presentation/screen/documentation/view_model/documentation_view_model.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_about_section.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_result_panel.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/documentation_upload_panel.dart';
import 'package:ai_language_translator/presentation/screen/documentation/widget/file_section.dart';
import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:ai_language_translator/presentation/theme/app_text_palette.dart';
import 'package:ai_language_translator/utility/constant/asset_constant.dart';
import 'package:ai_language_translator/utility/enumeration/action_status.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class DocumentationTabletLayout extends StatelessWidget {
  const DocumentationTabletLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.orientationOf(context) == .landscape;

    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          // Main content scrollable area
          SingleChildScrollView(
            padding: .only(
              left: 20,
              right: 20,
              top: context.h(24),
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Column(
              spacing: 32,
              children: [
                Material(
                  elevation: 4,
                  shadowColor: AppColorsPalette.black.withValues(alpha: 0.15),
                  borderRadius: .circular(9999),
                  child: const ChangeLanguageBar(),
                ),
                _buildContent(isLandscape, context),
              ],
            ),
          ),
          // Floating action button to reset the state after success
          BlocSelector<DocumentationViewModel, DocumentationState, bool>(
            selector: (state) => state.actionStatus == .success,
            builder: (context, isSuccess) {
              if (!isSuccess) return const SizedBox.shrink();

              return Positioned(
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
                child: CommonFloatingActionButton(
                  onPressed: () => context
                      .read<DocumentationViewModel>()
                      .setActionStatus(.initial),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isLandscape, BuildContext context) {
    // The content of the documentation screen changes based on the current action status (initial, loading, success)
    return BlocSelector<
      DocumentationViewModel,
      DocumentationState,
      ActionStatus
    >(
      selector: (state) => state.actionStatus,
      builder: (context, actionStatus) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildChildByStatus(actionStatus, isLandscape, context),
        );
      },
    );
  }

  Widget _buildChildByStatus(
    ActionStatus status,
    bool isLandscape,
    BuildContext context,
  ) {
    switch (status) {
      // The content displayed when the action status is loading
      case .loading:
        return Column(
          key: const ValueKey('loading'),
          spacing: 32,
          children: [
            const FileSection(),
            // The analyzing loading animation displayed while the document is being processed
            Column(
              children: [
                AnalyzingLoadingAnimation(
                  centerChild: Image.asset(
                    AssetConstant.icon.analyzing,
                    width: 80,
                  ),
                  size: 250,
                ),
                const SizedBox(height: 32),
                Text(
                  context.l10n.documentation_analyzing,
                  style: AppTypography.semiBold.copyWith(
                    fontSize: 30,
                    height: 32 / 24,
                    color: AppColorsPalette.slate900,
                  ),
                  textAlign: .center,
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.documentation_analyzing_description,
                  style: AppTypography.regular.copyWith(
                    fontSize: 20,
                    height: 26 / 16,
                    color: AppColorsPalette.gray850,
                  ),
                  textAlign: .center,
                ),
              ],
            ),
          ],
        );
      // The content displayed when the action status is success
      case .success:
        return const Column(
          key: ValueKey('success'),
          spacing: 32,
          children: [
            FileSection(isSuccess: true),
            // TODO: Remove mock data
            DocumentationResultPanel(
              language: 'ENGLISH',
              translatedText:
                  'Tôi muốn đặt bàn cho hai người vào tối nay, khoảng lúc 7 giờ rưỡi. Chúng tôi muốn một vị trí yên tĩnh, nếu có thể là ở góc phòng hoặc gần cửa sổ nhìn ra phố. Đây là một dịp kỷ niệm đặc biệt nên tôi rất mong có được không gian thoải mái nhất. Ngoài ra, tôi muốn hỏi liệu nhà hàng có thực đơn thuần chay hoặc các món ăn không chứa gluten hay không? Một người trong chúng tôi có chế độ ăn kiêng khá nghiêm ngặt. Nếu có thể chuẩn bị một chút bất ngờ nhỏ như nến hoặc hoa trên bàn, tôi sẽ rất trân trọng điều đó. Vui lòng xác nhận lại yêu cầu đặt chỗ này qua số điện thoại của tôi. Tôi cũng muốn biết liệu có...',
            ),
          ],
        );
      // The content displayed when the action status is initial or any other unhandled status
      case .initial:
      default:
        return Column(
          key: const ValueKey('initial'),
          spacing: 32,
          children: [
            const DocumentationUploadPanel(),
            DocumentationAboutSection(isLandscape: isLandscape),
          ],
        );
    }
  }
}
