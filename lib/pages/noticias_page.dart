import 'package:flutter/material.dart';

import '../services/rss_feed_service.dart';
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
        'Verifique sempre a atenuação (NRR) e use proteção adequada.',
  ),
  NewsItem(
    category: 'LEGISLAÇÃO & TRANSPORTE',
    title: 'Checklist obrigatório: CRAF, CR e Guia de Tráfego',
    summary:
        'Confira os documentos exigidos antes de sair para treinar ou competir.',
    body:
        'Para o transporte regular do equipamento até o clube ou competição, mantenha sempre '
        'o CR válido, o CRAF de cada arma e a respectiva Guia de Tráfego dentro da validade.',
  ),
];

class NoticiasPage extends StatefulWidget {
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
  State<NoticiasPage> createState() => _NoticiasPageState();
}

class _NoticiasPageState extends State<NoticiasPage> {
  List<NewsItem> _items = kShootingNews;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRss();
  }

  Future<void> _loadRss() async {
    setState(() => _loading = true);
    try {
      final entries = await RssFeedService.fetchGoogleNewsRss(
        'tiro esportivo CAC CBTP IPSC',
      );
      if (entries.isNotEmpty && mounted) {
        setState(() {
          _items = entries
              .map(
                (e) => NewsItem(
                  category: e.source.toUpperCase(),
                  title: e.title,
                  summary: e.pubDate,
                  body: '${e.title}\n\nFonte: ${e.source}\nLink: ${e.link}',
                ),
              )
              .toList();
        });
      }
    } catch (_) {
      // Fallback para artigos locais offline
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notícias do Tiro Esportivo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar RSS',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadRss,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRss,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final item = _items[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0x22D4AF37),
                        child: Icon(Icons.article_rounded,
                            color: AppTheme.amberGold),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${item.category}\n${item.summary}'),
                      isThreeLine: true,
                      onTap: () => NoticiasPage.showArticle(context, item),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
