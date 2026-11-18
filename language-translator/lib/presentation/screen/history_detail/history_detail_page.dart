import 'package:ai_language_translator/domain/model/history_item_model.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/history_detail_navigator.dart';
import 'package:ai_language_translator/presentation/screen/history_detail/widget/history_detail_view_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class HistoryDetailPage extends StatelessWidget {
  const HistoryDetailPage({super.key, this.item});

  final HistoryItemModel? item;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<HistoryDetailNavigator>(
          create: (_) => GetIt.instance<HistoryDetailNavigator>(),
        ),
      ],
      child: HistoryDetailViewContent(
        item: item ?? HistoryItemModel.defaultItem,
      ),
    );
  }
}
