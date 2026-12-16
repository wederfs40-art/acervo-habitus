import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sobre o Aplicativo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.shield_rounded,
            size: 64,
            color: AppTheme.amberGold,
          ),
          const SizedBox(height: 12),
          const Text(
            'Acervo & Habitus',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const Text(
            'Versão 1.0.0 • com.local.acervohabitus',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 20),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Aplicativo 100% offline-first para gestão de acervo de armas, '
                'documentos (CR, CRAF, Guias), clubes, habitualidade, estatísticas, '
                'leitura automática de PDF/OCR e backup em .zip.\n\n'
                '• Zero anúncios e zero rastreadores\n'
                '• Identidade visual inspirada no CTREC\n'
                '• Acesso integrado ao Portal PF (gov.br)',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
