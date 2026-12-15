import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class EstatisticasPage extends StatefulWidget {
  const EstatisticasPage({super.key});

  @override
  State<EstatisticasPage> createState() => _EstatisticasPageState();
}

class _EstatisticasPageState extends State<EstatisticasPage> {
  final _db = DatabaseHelper.instance;
  List<HabitualityRecord> _records = [];
  int _selectedYear = DateTime.now().year;
  int _tabIndex = 0; // 0 = Geral, 1 = Métricas
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getHabitualities();
    if (!mounted) return;
    setState(() {
      _records = items;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final yearRecords =
        _records.where((r) => r.dateTime.year == _selectedYear).toList();
    final totalShots = yearRecords.fold<int>(0, (s, r) => s + r.ammoCount);
    final ownShots = yearRecords
        .where((r) => !r.isClubWeapon)
        .fold<int>(0, (s, r) => s + r.ammoCount);
    final clubShots = totalShots - ownShots;
    final uniqueWeapons = yearRecords.map((r) => r.weaponName).toSet().length;
    final uniqueClubs = yearRecords.map((r) => r.clubName).toSet().length;

    final nacionalCount =
        yearRecords.where((r) => r.modality == 'Nacional').length;
    final estadualCount =
        yearRecords.where((r) => r.modality == 'Estadual').length;
    final treinoCount = yearRecords.where((r) => r.modality == 'Treino').length;

    final monthlyCounts = List<int>.filled(12, 0);
    for (final r in yearRecords) {
      monthlyCounts[r.dateTime.month - 1] += 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Estatísticas',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          DropdownButton<int>(
            value: _selectedYear,
            underline: const SizedBox.shrink(),
            items: [
              DateTime.now().year,
              DateTime.now().year - 1,
              DateTime.now().year - 2,
            ]
                .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                .toList(),
            onChanged: (y) {
              if (y != null) setState(() => _selectedYear = y);
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Geral')),
                    ButtonSegment(value: 1, label: Text('Métricas')),
                  ],
                  selected: {_tabIndex},
                  onSelectionChanged: (s) =>
                      setState(() => _tabIndex = s.first),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatMiniCard(
                        label: 'Práticas',
                        value: '${yearRecords.length}',
                        icon: Icons.calendar_today_rounded),
                    const SizedBox(width: 8),
                    _StatMiniCard(
                        label: 'Disparos',
                        value: '$totalShots',
                        icon: Icons.bolt_rounded),
                    const SizedBox(width: 8),
                    _StatMiniCard(
                        label: 'Armas',
                        value: '$uniqueWeapons',
                        icon: Icons.shield_rounded),
                    const SizedBox(width: 8),
                    _StatMiniCard(
                        label: 'Clubes',
                        value: '$uniqueClubs',
                        icon: Icons.location_on_rounded),
                  ],
                ),
                const SizedBox(height: 16),
                if (_tabIndex == 0) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Práticas por Mês',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 130,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(12, (i) {
                                final count = monthlyCounts[i];
                                final maxVal = monthlyCounts.reduce(
                                    (a, b) => a > b ? a : b);
                                final factor =
                                    maxVal == 0 ? 0.0 : count / maxVal;
                                const months = [
                                  'J',
                                  'F',
                                  'M',
                                  'A',
                                  'M',
                                  'J',
                                  'J',
                                  'A',
                                  'S',
                                  'O',
                                  'N',
                                  'D'
                                ];
                                return Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (count > 0)
                                        Text(
                                          '$count',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 80 * factor + 4,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        decoration: BoxDecoration(
                                          color: count > 0
                                              ? AppTheme.amberGold
                                              : Colors.grey
                                                  .withValues(alpha: 0.25),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(months[i],
                                          style: const TextStyle(fontSize: 11)),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Disparos',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 8),
                                Text('Própria: $ownShots'),
                                Text('Clube: $clubShots'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Habitualidades',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 8),
                                Text('Nacional: $nacionalCount'),
                                Text('Estadual: $estadualCount'),
                                Text('Treino: $treinoCount'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Média por Sessão',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            yearRecords.isEmpty
                                ? 'Sem registros no ano selecionado.'
                                : 'Média de ${(totalShots / yearRecords.length).toStringAsFixed(1)} disparos por prática.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _StatMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatMiniCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppTheme.amberGold),
              const SizedBox(height: 6),
              Text(
                value,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
