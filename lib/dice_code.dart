import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';

import 'dice_provider.dart';

class DiceWebView extends StatefulWidget {

  final Function(int) onDiceRolled;

  const DiceWebView({super.key, required this.onDiceRolled});

  @override
  State<DiceWebView> createState() => DiceWebViewState();
}

class DiceWebViewState extends State<DiceWebView> {
  late final WebViewController controller;

  bool isPageLoaded = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            isPageLoaded = true;
          },
        ),
      )
      ..addJavaScriptChannel(
        'DiceChannel',
        onMessageReceived: (message) {

          int diceValue = int.parse(message.message);

          widget.onDiceRolled(diceValue);

        },
      );



    loadHtml();
  }

  void rollDiceFromFlutter() {
    if (!isPageLoaded) {
      return;
    }
      print("🔥 Flutter method called");


    controller.runJavaScript("rollDice();");
  }

  Future<void> loadHtml() async {
    String html = await rootBundle.loadString('assets/dice/dice.html');

    controller.loadHtmlString(
      html,
      baseUrl: 'file:///android_asset/flutter_assets/',
    );
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: controller);
  }
}


