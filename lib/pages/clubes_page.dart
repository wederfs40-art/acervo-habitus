import 'package:flutter/material.dart';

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

  Future<void> _showAddModal() async {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final crCtrl = TextEditingController();
    final memberCtrl = TextEditingController();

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
                'Novo Clube / Entidade',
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
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(
                  labelText: 'Cidade / UF',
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
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await _db.insertClub(
                    ClubEntity(
                      name: nameCtrl.text.trim(),
                      cityState: cityCtrl.text.trim(),
                      crOrCnpj: crCtrl.text.trim(),
                      membershipNumber: memberCtrl.text.trim(),
                    ),
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Salvar Clube'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Clubes e Entidades',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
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
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.amberGold.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: AppTheme.amberGold,
                          ),
                        ),
                        title: Text(
                          c.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${c.cityState}${c.membershipNumber.isNotEmpty ? ' • Matrícula: ${c.membershipNumber}' : ''}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            if (c.id != null) {
                              await _db.deleteClub(c.id!);
                              _load();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
