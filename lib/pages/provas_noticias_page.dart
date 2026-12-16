import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ProvasNoticiasPage extends StatefulWidget {
  const ProvasNoticiasPage({super.key});

  @override
  State<ProvasNoticiasPage> createState() => _ProvasNoticiasPageState();
}

class _ProvasNoticiasPageState extends State<ProvasNoticiasPage> {
  final Set<String> _inscritos = {};

  final _provas = const [
    (
      '2ª Etapa — Torneio de Verão (Nível Nacional)',
      '17/12/2026 a 20/12/2026',
      'Liga Nacional dos Atiradores Desportivos',
    ),
    (
      'Campeonato Estadual .22 LR & Carabina',
      '10/01/2027 a 12/01/2027',
      'Federação Estadual de Tiro',
    ),
    (
      'Copa Regional de Pistola IPSC',
      '24/01/2027',
      'Clube de Tiro Redenção (CTREC)',
    ),
  ];

  final _noticias = const [
    (
      'Proteção Auditiva: 3 erros que comprometem sua audição',
      'Dicas práticas para escolher e usar abafadores corretamente no estande.',
    ),
    (
      'Checklist de Documentos para Transporte (CRAF + GT)',
      'Confira os documentos obrigatórios antes de sair para o clube.',
    ),
    (
      'Manutenção Preventiva após o Treino',
      'Boas práticas de limpeza e conservação do seu acervo.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Provas & Notícias',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Inscrições em Provas'),
              Tab(text: 'Notícias'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _provas.length,
              itemBuilder: (context, i) {
                final (titulo, data, org) = _provas[i];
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
                    subtitle: Text('$org\n$data'),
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
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _noticias.length,
              itemBuilder: (context, i) {
                final (titulo, resumo) = _noticias[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x22D4AF37),
                      child: Icon(
                        Icons.article_rounded,
                        color: AppTheme.amberGold,
                      ),
                    ),
                    title: Text(
                      titulo,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(resumo),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
