import 'package:flutter/material.dart';

class ProvasPage extends StatefulWidget {
  const ProvasPage({super.key});

  @override
  State<ProvasPage> createState() => _ProvasPageState();
}

class _ProvasPageState extends State<ProvasPage> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inscrições em Provas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView.builder(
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
    );
  }
}
