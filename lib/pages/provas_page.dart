import 'package:flutter/material.dart';

import '../services/rss_feed_service.dart';

class ProvasPage extends StatefulWidget {
  const ProvasPage({super.key});

  @override
  State<ProvasPage> createState() => _ProvasPageState();
}

class _ProvasPageState extends State<ProvasPage> {
  final Set<String> _inscritos = {};
  final _searchCtrl = TextEditingController();
  String _levelFilter = 'Todas';
  String _query = '';
  List<(String, String, String, String)> _provas = const [
    (
      '2ª Etapa — Torneio de Verão (Nível Nacional)',
      '17/12/2026 a 20/12/2026',
      'Liga Nacional dos Atiradores Desportivos',
      'Nacional',
    ),
    (
      'Campeonato Estadual .22 LR & Carabina',
      '10/01/2027 a 12/01/2027',
      'Federação Estadual de Tiro',
      'Estadual',
    ),
    (
      'Copa Regional de Pistola IPSC',
      '24/01/2027',
      'Clube de Tiro Redenção (CTREC)',
      'Regional',
    ),
  ];

  Future<void> _searchOnline() async {
    try {
      final q = _query.isEmpty
          ? 'campeonato etapa tiro esportivo CBTP IPSC'
          : 'campeonato tiro esportivo $_query';
      final entries = await RssFeedService.fetchGoogleNewsRss(q);
      if (entries.isNotEmpty && mounted) {
        setState(() {
          _provas = entries
              .map((e) => (e.title, e.pubDate, e.source, 'Nacional'))
              .toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _provas.where((p) {
      final (titulo, _, org, nivel) = p;
      final matchLevel = _levelFilter == 'Todas' || nivel == _levelFilter;
      final matchQuery = _query.isEmpty ||
          titulo.toLowerCase().contains(_query.toLowerCase()) ||
          org.toLowerCase().contains(_query.toLowerCase());
      return matchLevel && matchQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inscrições em Provas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Buscar provas online',
            icon: const Icon(Icons.travel_explore_rounded),
            onPressed: _searchOnline,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              onSubmitted: (_) => _searchOnline(),
              decoration: InputDecoration(
                hintText: 'Pesquisar provas (Nacional, Estadual, Regional)',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: _searchOnline,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['Todas', 'Nacional', 'Estadual', 'Regional']
                  .map(
                    (lvl) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(lvl),
                        selected: _levelFilter == lvl,
                        onSelected: (_) => setState(() => _levelFilter = lvl),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final (titulo, data, org, nivel) = filtered[i];
                final inscrito = _inscritos.contains(titulo);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.emoji_events_rounded),
                    ),
                    title: Text(
                      titulo,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('$nivel • $org\n$data'),
                    isThreeLine: true,
                    trailing: FilledButton(
                      onPressed: () {
                        setState(() {
                          if (inscrito) {
                            _inscritos.remove(titulo);
                          } else {
                            _inscritos.add(titulo);
                          }
                        });
                      },
                      child: Text(inscrito ? 'Inscrito' : 'Inscrever'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
