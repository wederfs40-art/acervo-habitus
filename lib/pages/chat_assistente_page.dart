import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
  String _apiKey = '';
  bool _thinking = false;
  final List<_ChatMsg> _messages = [
    const _ChatMsg(
      false,
      'Olá! Sou a assistente do Acervo & Habitus. '
      'Configure sua chave Gemini no ícone de chave acima para usar IA em tempo real, '
      'ou pergunte sobre seu acervo, documentos e disparos.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  Future<File> _keyFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'gemini_api_key.txt'));
  }

  Future<void> _loadApiKey() async {
    try {
      final f = await _keyFile();
      if (await f.exists()) {
        final k = (await f.readAsString()).trim();
        if (mounted) setState(() => _apiKey = k);
      }
    } catch (_) {}
  }

  Future<void> _configureApiKey() async {
    final keyCtrl = TextEditingController(text: _apiKey);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chave da API Gemini'),
        content: TextField(
          controller: keyCtrl,
          decoration: const InputDecoration(
            labelText: 'Cole sua API Key do Google AI Studio',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final k = keyCtrl.text.trim();
      final f = await _keyFile();
      await f.writeAsString(k, flush: true);
      if (mounted) setState(() => _apiKey = k);
    }
  }

  Future<void> _send(String text) async {
    final q = text.trim();
    if (q.isEmpty || _thinking) return;
    _ctrl.clear();
    setState(() {
      _messages.add(_ChatMsg(true, q));
      _thinking = true;
    });

    final reply = await _generateReply(q);
    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMsg(false, reply));
      _thinking = false;
    });
  }

  Future<String> _generateReply(String q) async {
    final db = DatabaseHelper.instance;
    final weapons = await db.getWeapons();
    final docs = await db.getDocuments();
    final habs = await db.getHabitualities();
    final shots = habs.fold<int>(0, (s, r) => s + r.ammoCount);

    if (_apiKey.isNotEmpty) {
      try {
        final contextSummary =
            'Dados do atirador: ${weapons.length} armas (${weapons.map((w) => '${w.displayName} ${w.caliber}').join(', ')}), '
            '${docs.length} documentos, ${habs.length} treinos e $shots disparos totais.';

        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey',
        );
        final res = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'systemInstruction': {
                  'parts': [
                    {
                      'text':
                          'Você é a assistente do app Acervo & Habitus para atiradores CAC no Brasil. '
                              'Responda em português de forma clara e objetiva. $contextSummary',
                    }
                  ],
                },
                'contents': [
                  {
                    'parts': [
                      {'text': q}
                    ],
                  }
                ],
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final text =
                candidates[0]['content']?['parts']?[0]?['text'] as String?;
            if (text != null && text.trim().isNotEmpty) return text.trim();
          }
        }
      } catch (_) {}
    }

    // Fallback offline
    final lower = q.toLowerCase();
    if (lower.contains('arma') || lower.contains('acervo')) {
      return weapons.isEmpty
          ? 'Você ainda não cadastrou armas no seu acervo.'
          : 'Você possui ${weapons.length} arma(s): ${weapons.map((w) => '${w.displayName} (${w.caliber})').join(', ')}.';
    }
    if (lower.contains('document') ||
        lower.contains('venc') ||
        lower.contains('craf')) {
      final expired = docs
          .where((d) => d.validityStatus == DocumentValidityStatus.expired)
          .length;
      final expiring = docs
          .where((d) => d.validityStatus == DocumentValidityStatus.expiringSoon)
          .length;
      return 'Você tem ${docs.length} documento(s): $expired vencido(s) e $expiring a vencer em 60 dias.';
    }
    if (lower.contains('disparo') ||
        lower.contains('treino') ||
        lower.contains('habit')) {
      return 'Você registrou ${habs.length} sessão(ões), totalizando $shots disparos.';
    }
    return 'Configure sua chave da API Gemini no ícone de chave acima para respostas completas com IA, ou pergunte sobre suas armas, documentos ou disparos.';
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
              'Assistente IA',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Configurar chave Gemini',
            icon: Icon(
              Icons.key_rounded,
              color: _apiKey.isNotEmpty ? AppTheme.statusValid : null,
            ),
            onPressed: _configureApiKey,
          ),
        ],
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
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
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
          if (_thinking) const LinearProgressIndicator(),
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
                    onPressed: _thinking ? null : () => _send(_ctrl.text),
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
