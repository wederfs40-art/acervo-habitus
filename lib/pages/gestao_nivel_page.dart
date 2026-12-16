import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class GestaoNivelPage extends StatefulWidget {
  const GestaoNivelPage({super.key});

  @override
  State<GestaoNivelPage> createState() => _GestaoNivelPageState();
}

class _GestaoNivelPageState extends State<GestaoNivelPage> {
  List<HabitualityRecord> _records = [];
  bool _loading = true;
  final int _currentYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await DatabaseHelper.instance.getHabitualities();
    if (!mounted) return;
    setState(() {
      _records = items.where((r) => r.dateTime.year == _currentYear).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final byCaliber = <String, List<HabitualityRecord>>{};
    for (final r in _records) {
      byCaliber.putIfAbsent(r.caliber, () => []).add(r);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Gestão de Nível ($_currentYear)',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : byCaliber.isEmpty
              ? const Center(
                  child: Text('Nenhuma habitualidade registrada neste ano.'),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: byCaliber.entries.map((entry) {
                    final list = entry.value;
                    final totalShots =
                        list.fold<int>(0, (s, r) => s + r.ammoCount);
                    final treinos =
                        list.where((r) => r.modality == 'Treino').length;
                    final estaduais =
                        list.where((r) => r.modality == 'Estadual').length;
                    final nacionais =
                        list.where((r) => r.modality == 'Nacional').length;
                    final progress = (list.length / 8).clamp(0.0, 1.0);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Calibre ${entry.key}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                Chip(label: Text('$totalShots disparos')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: progress,
                              color: AppTheme.amberGold,
                              backgroundColor:
                                  Colors.grey.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sessões: ${list.length} • Treino: $treinos • Estadual: $estaduais • Nacional: $nacionais',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
    );
  }
}
