import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PortalPfPage extends StatefulWidget {
  const PortalPfPage({super.key});

  @override
  State<PortalPfPage> createState() => _PortalPfPageState();
}

class _PortalPfPageState extends State<PortalPfPage> {
  static const String _portalUrl =
      'https://portal.pf.gov.br/portal-web-externo/#/solicitacoes';

  late final WebViewController _controller;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
        ),
      )
      ..loadRequest(Uri.parse(_portalUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Portal PF (gov.br)',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Voltar',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () async {
              if (await _controller.canGoBack()) {
                await _controller.goBack();
              }
            },
          ),
          IconButton(
            tooltip: 'Recarregar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _controller.reload(),
          ),
          IconButton(
            tooltip: 'Ir para Solicitações',
            icon: const Icon(Icons.home_rounded),
            onPressed: () => _controller.loadRequest(Uri.parse(_portalUrl)),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100)
            LinearProgressIndicator(value: _progress / 100.0),
          Expanded(
            child: WebViewWidget(controller: _controller),
          ),
        ],
      ),
    );
  }
}
