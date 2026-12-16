import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class _ChatMsg {
  final bool fromUser;
  final String text;
  const _ChatMsg(this.fromUser, this.text);
}

class ChatAssistentePage extends StatefulWidget {
  const ChatAssistentePage({super.key});

  @override
  State<ChatAssistentePage> createState() => _ChatAssistentePageState();
}

class _ChatAssistentePageState extends State<ChatAssistentePage> {
  final _ctrl = TextEditingController();
  final List<_ChatMsg> _messages = [
    const _ChatMsg(
      false,
      'Olá! Sou a assistente do Acervo & Habitus. '
      'Posso consultar seus dados locais (armas, documentos, disparos) ou tirar dúvidas sobre CR, CRAF e Guia de Tráfego.',
    ),
  ];

  Future<void> _send(String text) async {
    final q = text.trim();
    if (q.isEmpty) return;
    _ctrl.clear();
    setState(() => _messages.add(_ChatMsg(true, q)));

    final reply = await _generateReply(q.toLowerCase());
    if (!mounted) return;
    setState(() => _messages.add(_ChatMsg(false, reply)));
  }

  Future<String> _generateReply(String q) async {
    final db = DatabaseHelper.instance;
    if (q.contains('arma') || q.contains('acervo')) {
      final weapons = await db.getWeapons();
      if (weapons.isEmpty) {
        return 'Você ainda não cadastrou armas no seu acervo.';
      }
      return 'Você possui ${weapons.length} arma(s) no acervo: '
          '${weapons.map((w) => '${w.displayName} (${w.caliber})').join(', ')}.';
    }
    if (q.contains('document') || q.contains('venc') || q.contains('craf')) {
      final docs = await db.getDocuments();
      final expired = docs
          .where((d) => d.validityStatus == DocumentValidityStatus.expired)
          .length;
      final expiring = docs
          .where((d) => d.validityStatus == DocumentValidityStatus.expiringSoon)
          .length;
      return 'Você tem ${docs.length} documento(s) cadastrado(s): '
          '$expired vencido(s) e $expiring a vencer nos próximos 60 dias.';
    }
    if (q.contains('disparo') || q.contains('treino') || q.contains('habit')) {
      final habs = await db.getHabitualities();
      final shots = habs.fold<int>(0, (s, r) => s + r.ammoCount);
      return 'Você registrou ${habs.length} sessão(ões) de habitualidade, totalizando $shots disparos.';
    }
    if (q.contains('transporte') || q.contains('guia')) {
      return 'Para transportar seu equipamento até o clube ou competição, leve sempre: '
          'CR válido, CRAF da arma, Guia de Tráfego (GT) válida e documento oficial com foto.';
    }
    return 'Entendi! Posso consultar seu acervo ("quantas armas tenho?"), '
        'seus documentos ("tenho documentos vencidos?"), seus treinos ("quantos disparos já fiz?") '
        'ou regras de transporte.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/auth_welcome_mascot.jpg',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Assistente CTREC',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                'Quantas armas tenho?',
                'Documentos vencidos?',
                'Quantos disparos já fiz?',
                'Regras de transporte',
              ]
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(s),
                        onPressed: () => _send(s),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return Align(
                  alignment:
                      m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 290),
                    decoration: BoxDecoration(
                      color: m.fromUser
                          ? AppTheme.amberGold
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: m.fromUser
                            ? AppTheme.navyDeep
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'Pergunte algo à assistente...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.amberGold,
                      foregroundColor: AppTheme.navyDeep,
                    ),
                    onPressed: () => _send(_ctrl.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
