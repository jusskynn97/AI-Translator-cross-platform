import 'package:ai_language_translator/network/configuration/api_endpoint.dart';
import 'package:ai_language_translator/presentation/common/widget/word_detail_card.dart';
import 'package:ai_language_translator/utility/extension/build_context.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

bool isDictionaryWord(String word) =>
    RegExp(r"^\p{L}[\p{L}\p{M}'’\-]{0,79}$", unicode: true).hasMatch(word);

class HomeDictionaryCards extends StatefulWidget {
  const HomeDictionaryCards({
    super.key,
    required this.word,
    required this.language,
    required this.translatedText,
    required this.isLandscape,
  });

  final String word;
  final String language;
  final String translatedText;
  final bool isLandscape;

  @override
  State<HomeDictionaryCards> createState() => _HomeDictionaryCardsState();
}

class _HomeDictionaryCardsState extends State<HomeDictionaryCards> {
  late final Future<Map<String, dynamic>?> _entry = _lookup();

  Future<Map<String, dynamic>?> _lookup() async {
    final response = await GetIt.I<Dio>(instanceName: 'appDio')
        .post<Map<String, dynamic>>(
          ApiEndpoint.dictionaryLookup,
          data: {'word': widget.word, 'language': widget.language},
        );
    return response.data;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _entry,
      builder: (context, snapshot) {
        final entry = snapshot.data;
        String content(String key, String empty) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return 'Looking up Wiktionary…';
          }
          if (snapshot.hasError) return 'Dictionary unavailable. Try again.';
          final items = (entry?[key] as List?)?.whereType<String>().toList();
          return items == null || items.isEmpty ? empty : items.join('\n\n');
        }

        final cards = [
          WordDetailCard(
            title: context.l10n.title_example_card,
            content: content('examples', 'No example found.'),
            isLandscape: widget.isLandscape,
          ),
          WordDetailCard(
            title: context.l10n.title_translation_card,
            content: widget.translatedText,
            isLandscape: widget.isLandscape,
          ),
          WordDetailCard(
            title: context.l10n.title_definition_card,
            content: content('definitions', 'No definition found.'),
            isLandscape: widget.isLandscape,
          ),
        ];
        final article = Uri.tryParse(entry?['source_url'] as String? ?? '');
        return Column(
          crossAxisAlignment: .stretch,
          children: [
            if (widget.isLandscape)
              Row(
                crossAxisAlignment: .start,
                spacing: 16,
                children: cards.map((card) => Expanded(child: card)).toList(),
              )
            else
              Column(spacing: 16, children: cards),
            if (article != null &&
                article.scheme == 'https' &&
                article.host == 'en.wiktionary.org')
              Align(
                alignment: .centerLeft,
                child: TextButton(
                  onPressed: () => launchUrl(article),
                  child: const Text('Source: Wiktionary'),
                ),
              ),
          ],
        );
      },
    );
  }
}
