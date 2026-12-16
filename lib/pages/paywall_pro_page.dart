import 'package:flutter/material.dart';

import '../config/feature_flags.dart';
import '../theme/app_theme.dart';

class PaywallProPage extends StatelessWidget {
  const PaywallProPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Plano PRO',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              size: 64,
              color: AppTheme.amberGold,
            ),
            const SizedBox(height: 12),
            const Text(
              'Acervo & Habitus PRO',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  FeatureFlags.proPaywallEnabled
                      ? 'Assinatura ativa para recursos avançados.'
                      : 'Modo gratuito ativo: todos os recursos estão liberados (Paywall PRO desativado).',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
