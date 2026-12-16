import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class TorneiosPage extends StatefulWidget {
  const TorneiosPage({super.key});

  @override
  State<TorneiosPage> createState() => _TorneiosPageState();
}

class _TorneiosPageState extends State<TorneiosPage> {
  final _db = DatabaseHelper.instance;
  List<TournamentRecord> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await _db.getTournaments();
    if (!mounted) return;
    setState(() {
      _items = rows;
      _loading = false;
    });
  }

  Future<void> _showAddModal() async {
    final clubs = await _db.getClubs();
    final weapons = await _db.getWeapons();
    if (!mounted) return;
    final nameCtrl = TextEditingController();
    final clubCtrl = TextEditingController();
    final weaponCtrl = TextEditingController();
    final scoreCtrl = TextEditingController();
    final maxCtrl = TextEditingController(text: '100');
    final placeCtrl = TextEditingController();
    DateTime date = DateTime.now();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Registrar Campeonato / Torneio',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nome do Campeonato',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<ClubEntity>(
                decoration: const InputDecoration(
                  labelText: 'Selecionar Clube Cadastrado',
                  border: OutlineInputBorder(),
                ),
                hint: Text(clubs.isEmpty
                    ? 'Nenhum clube cadastrado'
                    : 'Escolha um clube'),
                items: clubs
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (c) {
                  if (c != null) clubCtrl.text = c.name;
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: clubCtrl,
                decoration: const InputDecoration(
                  labelText: 'Clube / Entidade',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<Weapon>(
                decoration: const InputDecoration(
                  labelText: 'Selecionar Arma do Acervo',
                  border: OutlineInputBorder(),
                ),
                hint: Text(weapons.isEmpty
                    ? 'Nenhuma arma cadastrada'
                    : 'Escolha uma arma'),
                items: weapons
                    .map((w) => DropdownMenuItem(
                        value: w,
                        child: Text('${w.displayName} (${w.caliber})')))
                    .toList(),
                onChanged: (w) {
                  if (w != null) {
                    weaponCtrl.text = '${w.displayName} (${w.caliber})';
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: weaponCtrl,
                decoration: const InputDecoration(
                  labelText: 'Arma / Calibre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: scoreCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Pontuação Obtida',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: maxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Máxima',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: placeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Posição',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await _db.insertTournament(
                    TournamentRecord(
                      name: nameCtrl.text.trim(),
                      date: date,
                      clubName: clubCtrl.text.trim(),
                      weaponCaliber: weaponCtrl.text.trim(),
                      score: double.tryParse(scoreCtrl.text.trim()) ?? 0,
                      maxScore: double.tryParse(maxCtrl.text.trim()) ?? 100,
                      placement: int.tryParse(placeCtrl.text.trim()) ?? 0,
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Salvar Resultado'),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final avgPct = _items.isEmpty
        ? 0.0
        : _items.map((e) => e.percentage).reduce((a, b) => a + b) /
            _items.length;

    double deltaPct = 0;
    if (_items.length >= 2) {
      deltaPct = _items.first.percentage - _items[1].percentage;
    }
    final projectedPct = (avgPct + (deltaPct * 0.5)).clamp(0.0, 100.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Torneios & Campeonatos',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo Resultado'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Análise de Melhorias & Projeção',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Média de aproveitamento: ${avgPct.toStringAsFixed(1)}%',
                        ),
                        if (_items.length >= 2)
                          Text(
                            'Tendência recente: ${deltaPct >= 0 ? '+' : ''}${deltaPct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: deltaPct >= 0
                                  ? AppTheme.statusValid
                                  : AppTheme.statusExpired,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        Text(
                          'Projeção para o próximo torneio: ${projectedPct.toStringAsFixed(1)}%',
                          style: const TextStyle(color: AppTheme.amberGold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('Nenhum campeonato registrado ainda.'),
                    ),
                  )
                else
                  ..._items.map(
                    (t) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.amberGold.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: AppTheme.amberGold,
                          ),
                        ),
                        title: Text(
                          t.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${t.clubName} • ${t.weaponCaliber}\n'
                          '${DateFormat('dd/MM/yyyy').format(t.date)} • ${t.score.toStringAsFixed(1)}/${t.maxScore.toStringAsFixed(1)} (${t.percentage.toStringAsFixed(1)}%)',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            if (t.id != null) {
                              await _db.deleteTournament(t.id!);
                              _load();
                            }
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
