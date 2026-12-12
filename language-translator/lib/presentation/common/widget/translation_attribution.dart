import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TranslationAttribution extends StatelessWidget {
  const TranslationAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => launchUrl(Uri.https('translate.google.com')),
      child: const Text('Powered by Google Translate'),
    );
  }
}
