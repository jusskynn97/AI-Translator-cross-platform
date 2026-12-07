import 'package:ai_language_translator/domain/model/document_file.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/document_preview_navigator.dart';
import 'package:ai_language_translator/presentation/screen/document_preview/widget/document_preview_view_content.dart';
import 'package:ai_language_translator/service/document_service/document_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class DocumentPreviewPage extends StatelessWidget {
  const DocumentPreviewPage({
    super.key,
    required this.file,
    this.onTranslate,
    this.documentService,
  });

  final DocumentFile file;
  final VoidCallback? onTranslate;
  final DocumentService? documentService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<DocumentPreviewNavigator>(
          create: (_) => GetIt.instance<DocumentPreviewNavigator>(),
        ),
      ],
      child: DocumentPreviewViewContent(
        file: file,
        onTranslate: onTranslate,
        documentService: documentService,
      ),
    );
  }
}
