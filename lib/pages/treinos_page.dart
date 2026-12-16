import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../data/database_helper.dart';
import '../models/models.dart';
import '../services/document_parser_service.dart';
import '../theme/app_theme.dart';
import 'estatisticas_page.dart';

class TreinosPage extends StatefulWidget {
  const TreinosPage({super.key});

  @override
  State<TreinosPage> createState() => _TreinosPageState();
}

class _TreinosPageState extends State<TreinosPage> {
  final _db = DatabaseHelper.instance;
  final _searchCtrl = TextEditingController();
  List<HabitualityRecord> _records = [];
  List<Weapon> _weapons = [];
  List<ClubEntity> _clubs = [];
  ShooterProfile? _profile;
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getHabitualities();
    final weapons = await _db.getWeapons();
    final clubs = await _db.getClubs();
    final profile = await _db.getProfile();
    if (!mounted) return;
    setState(() {
      _records = items;
      _weapons = weapons;
      _clubs = clubs;
      _profile = profile;
      _loading = false;
    });
  }

  Future<void> _showAddModal() async {
    final clubs = await _db.getClubs();
    final weapons = await _db.getWeapons();
    final profile = await _db.getProfile();
    if (!mounted) return;
    setState(() {
      _clubs = clubs;
      _weapons = weapons;
      _profile = profile;
    });

    final clubCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final weaponCtrl = TextEditingController();
    final caliberCtrl = TextEditingController();
    final ammoCtrl = TextEditingController(text: '50');
    final sigmaCtrl = TextEditingController();
    final crCtrl = TextEditingController(text: _profile?.crNumber ?? '');
    String modality = 'Treino';
    bool isClubWeapon = false;
    int? selectedWeaponId;
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    String anexoPath = '';
    bool runningOcr = false;

    Future<void> handleAttachment(
      String rawPath,
      StateSetter setModalState,
    ) async {
      final savedPath = await DocumentParserService.saveLocalCopy(rawPath);
      setModalState(() {
        anexoPath = savedPath;
        runningOcr = true;
      });

      try {
        final ocr = await DocumentParserService.parseFile(savedPath);
        setModalState(() {
          if (ocr.eventDate != null) selectedDate = ocr.eventDate!;
          if (ocr.clubName != null && clubCtrl.text.isEmpty) {
            clubCtrl.text = ocr.clubName!;
          }
          if (ocr.ammoCount != null) {
            ammoCtrl.text = '${ocr.ammoCount}';
          }
        });
      } finally {
        setModalState(() => runningOcr = false);
      }
    }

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
                  'Registrar Habitualidade',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<ClubEntity>(
                  decoration: const InputDecoration(
                    labelText: 'Selecionar Clube Cadastrado',
                    border: OutlineInputBorder(),
                  ),
                  hint: Text(
                    _clubs.isEmpty
                        ? 'Nenhum clube cadastrado (preencha abaixo)'
                        : 'Escolha um clube',
                  ),
                  items: _clubs
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (c) {
                    if (c != null) {
                      setModalState(() {
                        clubCtrl.text = c.name;
                        if (c.cityState.isNotEmpty) {
                          locationCtrl.text = c.cityState;
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: clubCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clube de Tiro',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Localização / Cidade (opcional)',
                    prefixIcon: Icon(Icons.location_on_rounded),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Weapon>(
                  decoration: const InputDecoration(
                    labelText: 'Selecionar Arma do Acervo',
                    border: OutlineInputBorder(),
                  ),
                  hint: Text(
                    _weapons.isEmpty
                        ? 'Nenhuma arma no acervo (preencha abaixo)'
                        : 'Escolha uma arma',
                  ),
                  items: _weapons
                      .map((w) => DropdownMenuItem(
                            value: w,
                            child: Text('${w.displayName} (${w.caliber})'),
                          ))
                      .toList(),
                  onChanged: (w) {
                    if (w != null) {
                      setModalState(() {
                        selectedWeaponId = w.id;
                        weaponCtrl.text = w.displayName;
                        caliberCtrl.text = w.caliber;
                        isClubWeapon = w.isClubWeapon;
                        sigmaCtrl.text = w.sigmaSinarm;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: weaponCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Arma Utilizada',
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
                          labelText: 'Calibre',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: ammoCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Disparos',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sigmaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'SIGMA da Arma',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: crCtrl,
                        decoration: const InputDecoration(
                          labelText: 'CR do Atirador',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: modality,
                  decoration: const InputDecoration(
                    labelText: 'Modalidade',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Treino', child: Text('Treino')),
                    DropdownMenuItem(
                        value: 'Estadual', child: Text('Estadual')),
                    DropdownMenuItem(
                        value: 'Nacional', child: Text('Nacional')),
                  ],
                  onChanged: (v) =>
                      setModalState(() => modality = v ?? 'Treino'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Arma do Clube'),
                  value: isClubWeapon,
                  onChanged: (v) => setModalState(() => isClubWeapon = v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2015),
                            lastDate:
                                DateTime.now().add(const Duration(days: 1)),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded),
                        label: Text(
                          DateFormat('dd/MM/yyyy').format(selectedDate),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setModalState(() => selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded),
                        label: Text(selectedTime.format(ctx)),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: runningOcr
                            ? null
                            : () async {
                                final res = await FilePicker.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: [
                                    'pdf',
                                    'jpg',
                                    'jpeg',
                                    'png'
                                  ],
                                );
                                if (res.isNotEmpty &&
                                    res.single.path != null) {
                                  await handleAttachment(
                                    res.single.path!,
                                    setModalState,
                                  );
                                }
                              },
                        icon: const Icon(Icons.attach_file_rounded),
                        label: const Text('Anexar Súmula'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: runningOcr
                            ? null
                            : () async {
                                final picked = await ImagePicker().pickImage(
                                  source: ImageSource.camera,
                                  imageQuality: 85,
                                );
                                if (picked != null) {
                                  await handleAttachment(
                                    picked.path,
                                    setModalState,
                                  );
                                }
                              },
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: const Text('Fotografar'),
                      ),
                    ),
                  ],
                ),
                if (runningOcr) ...[
                  const SizedBox(height: 6),
                  const LinearProgressIndicator(),
                ],
                if (anexoPath.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Anexo: ${p.basename(anexoPath)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    if (clubCtrl.text.trim().isEmpty ||
                        weaponCtrl.text.trim().isEmpty ||
                        caliberCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final ammo = int.tryParse(ammoCtrl.text.trim()) ?? 0;
                    final fullDateTime = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                    await _db.insertHabituality(
                      HabitualityRecord(
                        dateTime: fullDateTime,
                        clubName: clubCtrl.text.trim(),
                        locationLabel: locationCtrl.text.trim(),
                        weaponId: selectedWeaponId,
                        weaponName: weaponCtrl.text.trim(),
                        caliber: caliberCtrl.text.trim(),
                        ammoCount: ammo,
                        modality: modality,
                        isClubWeapon: isClubWeapon,
                        notes: [
                          if (sigmaCtrl.text.trim().isNotEmpty)
                            'SIGMA: ${sigmaCtrl.text.trim()}',
                          if (crCtrl.text.trim().isNotEmpty)
                            'CR: ${crCtrl.text.trim()}',
                        ].join(' • '),
                        anexoPath: anexoPath,
                      ),
                    );
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Salvar Registro'),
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
    final totalShots = _records.fold<int>(0, (s, r) => s + r.ammoCount);
    final byCaliber = <String, int>{};
    for (final r in _records) {
      byCaliber[r.caliber] = (byCaliber[r.caliber] ?? 0) + r.ammoCount;
    }

    final filtered = _records.where((r) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return r.clubName.toLowerCase().contains(q) ||
          r.modality.toLowerCase().contains(q) ||
          r.weaponName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Habitualidade',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Estatísticas',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EstatisticasPage()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Adicionar Habitualidade'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Buscar por Clube/Modalidade',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estatísticas de Disparos',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total acumulado: $totalShots disparos em ${_records.length} sessão(ões)',
                        ),
                        if (byCaliber.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: byCaliber.entries
                                .map(
                                  (e) => Chip(
                                    label: Text('${e.key}: ${e.value}'),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('Nenhum treino encontrado.'),
                    ),
                  )
                else
                  ...filtered.map(
                    (r) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.amberGold.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.track_changes_rounded,
                            color: AppTheme.amberGold,
                          ),
                        ),
                        title: Text(
                          '${r.weaponName} (${r.caliber})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${r.modality} • ${r.clubName}${r.locationLabel.isNotEmpty ? ' (${r.locationLabel})' : ''}\n${DateFormat('dd/MM/yyyy • HH:mm').format(r.dateTime)} • ${r.ammoCount} disparos',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            if (r.id != null) {
                              await _db.deleteHabituality(r.id!);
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
