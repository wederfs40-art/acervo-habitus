import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class ClubesPage extends StatefulWidget {
  const ClubesPage({super.key});

  @override
  State<ClubesPage> createState() => _ClubesPageState();
}

class _ClubesPageState extends State<ClubesPage> {
  final _db = DatabaseHelper.instance;
  List<ClubEntity> _clubs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getClubs();
    if (!mounted) return;
    setState(() {
      _clubs = items;
      _loading = false;
    });
  }

  Future<LatLng> _getCurrentLatLng() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return const LatLng(-8.03, -50.03);
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return const LatLng(-8.03, -50.03);
      }
      final pos = await Geolocator.getCurrentPosition();
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return const LatLng(-8.03, -50.03);
    }
  }

  Future<LatLng?> _pickLocationOnMap() async {
    final initial = await _getCurrentLatLng();
    if (!mounted) return null;
    LatLng selected = initial;

    return showDialog<LatLng>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 440,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.map_rounded, color: AppTheme.amberGold),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Toque no mapa para marcar o clube',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: initial,
                      initialZoom: 13,
                      onTap: (_, point) =>
                          setDialogState(() => selected = point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.local.acervohabitus',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: selected,
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_pin,
                              color: AppTheme.statusExpired,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${selected.latitude.toStringAsFixed(4)}, ${selected.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(ctx, selected),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Confirmar'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showClubModal({ClubEntity? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final cityCtrl = TextEditingController(text: existing?.cityState ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final crCtrl = TextEditingController(text: existing?.crOrCnpj ?? '');
    final memberCtrl =
        TextEditingController(text: existing?.membershipNumber ?? '');
    String logoPath = existing?.logoPath ?? '';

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
                  existing == null ? 'Novo Clube / Entidade' : 'Editar Clube',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Clube',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Cidade / UF ou Coordenadas',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Selecionar no Mapa (GPS)',
                      onPressed: () async {
                        final point = await _pickLocationOnMap();
                        if (point != null) {
                          setModalState(() {
                            cityCtrl.text =
                                'GPS: ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}';
                          });
                        }
                      },
                      icon: const Icon(Icons.my_location_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Endereço completo (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: crCtrl,
                  decoration: const InputDecoration(
                    labelText: 'CR ou CNPJ do Clube (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: memberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nº Matrícula / Sócio (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 80,
                      maxWidth: 600,
                    );
                    if (picked != null) {
                      setModalState(() => logoPath = picked.path);
                    }
                  },
                  icon: const Icon(Icons.image_rounded),
                  label: Text(
                    logoPath.isEmpty
                        ? 'Selecionar Logo do Clube'
                        : 'Logo selecionada',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final club = ClubEntity(
                      id: existing?.id,
                      name: nameCtrl.text.trim(),
                      cityState: cityCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                      crOrCnpj: crCtrl.text.trim(),
                      membershipNumber: memberCtrl.text.trim(),
                      logoPath: logoPath,
                    );
                    if (existing == null) {
                      await _db.insertClub(club);
                    } else {
                      await _db.updateClub(club);
                    }
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: Text(existing == null ? 'Salvar Clube' : 'Atualizar'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Clubes e Entidades',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showClubModal(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Adicionar Clube'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _clubs.isEmpty
              ? const Center(
                  child: Text('Nenhum clube cadastrado ainda.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: _clubs.length,
                  itemBuilder: (context, index) {
                    final c = _clubs[index];
                    final hasLogo = c.logoPath.isNotEmpty &&
                        File(c.logoPath).existsSync();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        onTap: () => _showClubModal(existing: c),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.amberGold.withValues(alpha: 0.2),
                          backgroundImage:
                              hasLogo ? FileImage(File(c.logoPath)) : null,
                          child: !hasLogo
                              ? const Icon(
                                  Icons.location_on_rounded,
                                  color: AppTheme.amberGold,
                                )
                              : null,
                        ),
                        title: Text(
                          c.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${c.cityState}${c.membershipNumber.isNotEmpty ? ' • Matrícula: ${c.membershipNumber}' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Editar',
                              icon: const Icon(Icons.edit_rounded),
                              onPressed: () => _showClubModal(existing: c),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                if (c.id != null) {
                                  await _db.deleteClub(c.id!);
                                  _load();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
