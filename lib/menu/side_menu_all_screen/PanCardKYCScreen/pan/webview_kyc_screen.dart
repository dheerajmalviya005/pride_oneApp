import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewKycScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebviewKycScreen({
    super.key,
    required this.url,
    this.title = "KYC Verification",
  });

  @override
  State<WebviewKycScreen> createState() => _WebviewKycScreenState();
}

class _WebviewKycScreenState extends State<WebviewKycScreen> {
  late final WebViewController controller;

  bool loading = true;
  bool _successHandled = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() => loading = true);
            }
          },
          onPageFinished: (_) async {
            if (mounted) {
              setState(() => loading = false);
            }
            await _autoClickRedirectIfPresent();
          },
          onNavigationRequest: (request) {
            final url = request.url.toLowerCase();

            final isSuccessCallback =
                url.contains('/v5/nsdl/callback/') ||
                url.contains('nsdl/callback') ||
                url.contains('callback/');

            if (isSuccessCallback) {
              _handleSuccessNavigation();
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
          onWebResourceError: (_) {},
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _autoClickRedirectIfPresent() async {
    try {
      await controller.runJavaScript('''
        (function () {
          function tryClick() {
            const selectors = ['a', 'button', '[role="button"]', 'input[type="button"]', 'input[type="submit"]'];
            const keywords = [
              'click here to redirect',
              'redirect',
              'continue',
              'proceed',
              'next',
              'open'
            ];

            for (const selector of selectors) {
              const elements = document.querySelectorAll(selector);
              for (const el of elements) {
                const text = ((el.innerText || el.textContent || el.value || '') + '').toLowerCase().trim();
                if (!text) continue;

                for (const keyword of keywords) {
                  if (text.includes(keyword)) {
                    el.click();
                    return true;
                  }
                }
              }
            }
            return false;
          }

          tryClick();
          setTimeout(tryClick, 700);
          setTimeout(tryClick, 1500);
          setTimeout(tryClick, 2500);
        })();
      ''');
    } catch (_) {}
  }

  void _handleSuccessNavigation() {
    if (_successHandled) return;
    _successHandled = true;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("KYC completed successfully")));

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
