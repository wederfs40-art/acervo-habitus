import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NewsItem {
  final String category;
  final String title;
  final String summary;
  final String body;

  const NewsItem({
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
  });
}

const List<NewsItem> kShootingNews = [
  NewsItem(
    category: 'PROTEÇÃO AUDITIVA',
    title: '3 erros que comprometem sua audição no estande',
    summary:
        'Saiba como escolher e ajustar abafadores eletrônicos e de concha.',
    body:
        'A exposição repetida a disparos sem vedação adequada causa perda auditiva irreversível. '
        'Verifique sempre a atenuação (NRR), evite hastes de óculos que abram frestas na almofada '
        'e combine protetor intra-auricular com abafador de concha em estandes fechados.',
  ),
  NewsItem(
    category: 'LEGISLAÇÃO & TRANSPORTE',
    title: 'Checklist obrigatório: CRAF, CR e Guia de Tráfego',
    summary:
        'Confira os documentos exigidos antes de sair para treinar ou competir.',
    body:
        'Para o transporte regular do equipamento até o clube ou competição, mantenha sempre '
        'o CR válido, o CRAF de cada arma e a respectiva Guia de Tráfego dentro da validade, '
        'além de documento oficial com foto.',
  ),
  NewsItem(
    category: 'MANUTENÇÃO',
    title: 'Cuidados pós-treino para preservar seu acervo',
    summary:
        'Rotina rápida de limpeza de cano, ferrolho e lubrificação correta.',
    body:
        'Após cada sessão de habitualidade, remova resíduos de pólvora do cano e rampa de alimentação, '
        'aplique solvente adequado e finalize com uma fina camada de óleo protetivo nas guias.',
  ),
];

class NoticiasPage extends StatelessWidget {
  const NoticiasPage({super.key});

  static void showArticle(BuildContext context, NewsItem item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.category,
                style: const TextStyle(
                  color: AppTheme.amberGold,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              Text(item.body),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notícias do Tiro Esportivo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: kShootingNews.length,
        itemBuilder: (context, i) {
          final item = kShootingNews[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0x22D4AF37),
                child: Icon(Icons.article_rounded, color: AppTheme.amberGold),
              ),
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${item.category}\n${item.summary}'),
              isThreeLine: true,
              onTap: () => showArticle(context, item),
            ),
          );
        },
      ),
    );
  }
}
