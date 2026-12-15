import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class AcervoPage extends StatefulWidget {
  const AcervoPage({super.key});

  @override
  State<AcervoPage> createState() => _AcervoPageState();
}

class _AcervoPageState extends State<AcervoPage> {
  final _db = DatabaseHelper.instance;
  List<Weapon> _weapons = [];
  String _filter = 'Todas';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getWeapons();
    if (!mounted) return;
    setState(() {
      _weapons = items;
      _loading = false;
    });
  }

  Future<void> _showAddModal() async {
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final caliberCtrl = TextEditingController();
    final serialCtrl = TextEditingController();
    final sigmaCtrl = TextEditingController();
    String type = 'Pistola';
    String sizeCategory = 'Curta';
    String boreType = 'Raiada';
    String usageControl = 'Permitido';
    String category = 'Tiro Desportivo';
    String docStatus = 'Regular';
    bool isClub = false;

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
                  'Nova Arma no Acervo',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: brandCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Marca (ex: Taurus, Glock)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: modelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Modelo (ex: TS9, G17 Gen5)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: caliberCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Calibre (ex: 9x19 mm)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: type,
                        decoration: const InputDecoration(
                          labelText: 'Tipo',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Pistola', child: Text('Pistola')),
                          DropdownMenuItem(
                              value: 'Revólver', child: Text('Revólver')),
                          DropdownMenuItem(
                              value: 'Carabina', child: Text('Carabina')),
                          DropdownMenuItem(
                              value: 'Espingarda', child: Text('Espingarda')),
                          DropdownMenuItem(
                              value: 'Rifle', child: Text('Rifle')),
                        ],
                        onChanged: (v) =>
                            setModalState(() => type = v ?? 'Pistola'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: sizeCategory,
                        decoration: const InputDecoration(
                          labelText: 'Porte',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Curta', child: Text('Curta')),
                          DropdownMenuItem(
                              value: 'Longa', child: Text('Longa')),
                        ],
                        onChanged: (v) =>
                            setModalState(() => sizeCategory = v ?? 'Curta'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: boreType,
                        decoration: const InputDecoration(
                          labelText: 'Alma',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Raiada', child: Text('Raiada')),
                          DropdownMenuItem(value: 'Lisa', child: Text('Lisa')),
                        ],
                        onChanged: (v) =>
                            setModalState(() => boreType = v ?? 'Raiada'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: usageControl,
                        decoration: const InputDecoration(
                          labelText: 'Uso',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'Permitido', child: Text('Permitido')),
                          DropdownMenuItem(
                              value: 'Restrito', child: Text('Restrito')),
                        ],
                        onChanged: (v) => setModalState(
                            () => usageControl = v ?? 'Permitido'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: serialCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nº Série',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: sigmaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sigma / SINARM',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Acervo',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'Tiro Desportivo',
                        child: Text('Tiro Desportivo')),
                    DropdownMenuItem(value: 'Caça', child: Text('Caça')),
                    DropdownMenuItem(value: 'Coleção', child: Text('Coleção')),
                  ],
                  onChanged: (v) =>
                      setModalState(() => category = v ?? 'Tiro Desportivo'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: docStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status Documental',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Regular', child: Text('Regular')),
                    DropdownMenuItem(
                        value: 'Aguardando Guia EB',
                        child: Text('Aguardando Guia EB')),
                    DropdownMenuItem(
                        value: 'Aguardando Guia PF',
                        child: Text('Aguardando Guia PF')),
                  ],
                  onChanged: (v) =>
                      setModalState(() => docStatus = v ?? 'Regular'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Arma de Clube / Terceiros'),
                  value: isClub,
                  onChanged: (v) => setModalState(() => isClub = v),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () async {
                    if (brandCtrl.text.trim().isEmpty ||
                        modelCtrl.text.trim().isEmpty ||
                        caliberCtrl.text.trim().isEmpty) {
                      return;
                    }
                    await _db.insertWeapon(
                      Weapon(
                        brand: brandCtrl.text.trim(),
                        model: modelCtrl.text.trim(),
                        type: type,
                        caliber: caliberCtrl.text.trim(),
                        sizeCategory: sizeCategory,
                        boreType: boreType,
                        usageControl: usageControl,
                        serialNumber: serialCtrl.text.trim(),
                        sigmaSinarm: sigmaCtrl.text.trim(),
                        collectionCategory: category,
                        docStatus: docStatus,
                        isClubWeapon: isClub,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Salvar Arma'),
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
    final filtered = _weapons.where((w) {
      if (_filter == 'Pessoal') return !w.isClubWeapon;
      if (_filter == 'Clube') return w.isClubWeapon;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Meu Acervo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Adicionar Arma'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Todas', label: Text('Todas')),
                ButtonSegment(value: 'Pessoal', label: Text('Pessoal')),
                ButtonSegment(value: 'Clube', label: Text('Clube')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(
                        child: Text('Nenhuma arma cadastrada neste filtro.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final w = filtered[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.amberGold.withValues(alpha: 0.2),
                                child: Icon(
                                  w.isClubWeapon
                                      ? Icons.groups_rounded
                                      : Icons.shield_rounded,
                                  color: AppTheme.amberGold,
                                ),
                              ),
                              title: Text(
                                '${w.displayName} • ${w.caliber}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${w.sizeCategory} | ${w.boreType} | ${w.usageControl}\n'
                                'Sigma: ${w.sigmaSinarm.isEmpty ? '-' : w.sigmaSinarm} • Série: ${w.serialNumber.isEmpty ? '-' : w.serialNumber}',
                              ),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () async {
                                  if (w.id != null) {
                                    await _db.deleteWeapon(w.id!);
                                    _load();
                                  }
                                },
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
