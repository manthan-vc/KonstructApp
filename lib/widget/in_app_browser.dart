// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';

class InAppBrowser extends StatefulWidget {
  const InAppBrowser({super.key, required this.webUrl});

  final String webUrl;

  @override
  State<InAppBrowser> createState() => _InAppBrowserState();
}

class _InAppBrowserState extends State<InAppBrowser> {
  InAppWebViewController? webController;

  bool injected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(
            url: WebUri(
              widget.webUrl,
            ),
          ),
          onWebViewCreated: (controller) {
            webController = controller;
          },
          onLoadStop: (controller, url) async {
            if (injected) return;
            injected = true;
            final localToken = await LocalPreference.getAccessToken();
            final token = localToken;
            final userData = {};
            await controller.evaluateJavascript(
              source: """
              localStorage.setItem(
                'USER_DATA',
                '${jsonEncode(userData)}'
              );
              localStorage.setItem(
                'token',
                '$token'
              );
              localStorage.setItem(
                'access_token',
                '$token'
              );
              localStorage.setItem(
                'jwt',
                '$token'
              );

              """,
            );

            await controller.reload();
          },
        ),
      ),
    );
  }
}
