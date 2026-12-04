import 'package:ai_language_translator/presentation/theme/app_colors_palette.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CommonWebview extends StatefulWidget {
  const CommonWebview({super.key, required this.url});

  final String url;

  @override
  State<CommonWebview> createState() => _CommonWebviewState();
}

class _CommonWebviewState extends State<CommonWebview> {
  late WebViewController controller;
  var loadingPercentage = 0;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setBackgroundColor(AppColorsPalette.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) => setState(() {
            loadingPercentage = 0;
          }),
          onProgress: (progress) => setState(() {
            loadingPercentage = progress;
          }),
          onPageFinished: (url) => setState(() {
            loadingPercentage = 100;
          }),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: controller),
        loadingPercentage < 100
            ? LinearProgressIndicator(
                backgroundColor: AppColorsPalette.white,
                color: AppColorsPalette.blue400,
                value: loadingPercentage / 100,
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
