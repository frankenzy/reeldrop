import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/android_bridge.dart';
import '../data/facebook_session.dart';

/// Connexion au vrai Facebook dans une page intégrée. ReelDrop ne voit que les
/// cookies de session, jamais le mot de passe. Le cookie `c_user`, présent une
/// fois connecté, signale la réussite.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.session, required this.bridge});

  final FacebookSession session;
  final AndroidBridge bridge;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _saved = false;
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) => _capture(),
        onUrlChange: (_) => _capture(),
      ),
    )
    ..loadRequest(Uri.https('www.facebook.com', '/login'));

  Future<void> _capture() async {
    if (_saved) return;
    final cookies = await widget.bridge.facebookCookies();
    if (cookies == null || !cookies.contains('c_user=')) return;
    _saved = true;
    await widget.session.save(cookies);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Connexion à Facebook')),
    body: WebViewWidget(controller: _controller),
  );
}
