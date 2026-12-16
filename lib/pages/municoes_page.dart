import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class MunicoesPage extends StatefulWidget {
  const MunicoesPage({super.key});

  @override
  State<MunicoesPage> createState() => _MunicoesPageState();
}

class _MunicoesPageState extends State<MunicoesPage> {
  final _db = DatabaseHelper.instance;
  List<AmmoMovement> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await _db.getAmmoMovements();
    if (!mounted) return;
    setState(() {
      _items = rows;
      _loading = false;
    });
  }

  Future<void> _showAddModal() async {
    final weapons = await _db.getWeapons();
    if (!mounted) return;
    final caliberCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '50');
    final notesCtrl = TextEditingController();
    bool isPurchase = true;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                  'Movimentação de Munição',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Compra / Entrada')),
                    ButtonSegment(value: false, label: Text('Uso / Saída')),
                  ],
                  selected: {isPurchase},
                  onSelectionChanged: (s) =>
                      setModalState(() => isPurchase = s.first),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Weapon>(
                  decoration: const InputDecoration(
                    labelText: 'Selecionar Arma do Acervo (preenche calibre)',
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
                      setModalState(() => caliberCtrl.text = w.caliber);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: caliberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Calibre (ex: 9x19mm, 12 GA)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: brandCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Marca / Lote',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantidade',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nota Fiscal / Observação (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    if (caliberCtrl.text.trim().isEmpty) return;
                    final q = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                    await _db.insertAmmoMovement(
                      AmmoMovement(
                        caliber: caliberCtrl.text.trim(),
                        brandBatch: brandCtrl.text.trim(),
                        quantity: isPurchase ? q : -q,
                        date: DateTime.now(),
                        notes: notesCtrl.text.trim(),
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final stock = <String, int>{};
    for (final m in _items) {
      stock[m.caliber] = (stock[m.caliber] ?? 0) + m.quantity;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Controle de Munições',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova Movimentação'),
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
                          'Estoque Atual por Calibre',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (stock.isEmpty)
                          const Text('Nenhuma munição em estoque.')
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: stock.entries
                                .map((e) => Chip(
                                      label: Text('${e.key}: ${e.value} un.'),
                                    ))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ..._items.map(
                  (m) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (m.quantity >= 0
                                ? AppTheme.statusValid
                                : AppTheme.statusExpired)
                            .withValues(alpha: 0.16),
                        child: Icon(
                          m.quantity >= 0
                              ? Icons.add_rounded
                              : Icons.remove_rounded,
                          color: m.quantity >= 0
                              ? AppTheme.statusValid
                              : AppTheme.statusExpired,
                        ),
                      ),
                      title: Text(
                        '${m.caliber} • ${m.quantity >= 0 ? '+${m.quantity}' : m.quantity} un.',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${m.brandBatch} • ${DateFormat('dd/MM/yyyy').format(m.date)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () async {
                          if (m.id != null) {
                            await _db.deleteAmmoMovement(m.id!);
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
