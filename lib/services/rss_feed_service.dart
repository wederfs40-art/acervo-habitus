import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class RssEntry {
  final String title;
  final String source;
  final String pubDate;
  final String link;

  const RssEntry({
    required this.title,
    required this.source,
    required this.pubDate,
    required this.link,
  });
}

class RssFeedService {
  static Future<List<RssEntry>> fetchGoogleNewsRss(String query) async {
    final encoded = Uri.encodeQueryComponent(query);
    final url = Uri.parse(
      'https://news.google.com/rss/search?q=$encoded&hl=pt-BR&gl=BR&ceid=BR:pt-419',
    );
    final res = await http.get(url).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return [];

    final doc = XmlDocument.parse(res.body);
    final items = doc.findAllElements('item');
    final list = items.take(20).map((node) {
      final rawTitle = node.getElement('title')?.innerText ?? '';
      final parts = rawTitle.split(' - ');
      final title = parts.length > 1
          ? parts.sublist(0, parts.length - 1).join(' - ')
          : rawTitle;
      final source = parts.length > 1 ? parts.last : 'Notícia';
      return RssEntry(
        title: title.trim(),
        source: source.trim(),
        pubDate: node.getElement('pubDate')?.innerText ?? '',
        link: node.getElement('link')?.innerText ?? '',
      );
    }).toList();

    list.sort((a, b) {
      try {
        final da = HttpDate.parse(a.pubDate);
        final db = HttpDate.parse(b.pubDate);
        return db.compareTo(da);
      } catch (_) {
        return 0;
      }
    });
    return list;
  }
}
