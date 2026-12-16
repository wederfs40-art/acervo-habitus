import 'dart:io';

import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import 'backup_relatorios_page.dart';
import 'carteirinha_page.dart';
import 'clubes_page.dart';
import 'despachante_page.dart';
import 'editar_perfil_page.dart';
import 'estande_game_page.dart';
import 'estatisticas_page.dart';
import 'financeiro_page.dart';
import 'fps_arena_game_page.dart';
import 'gestao_nivel_page.dart';
import 'municoes_page.dart';
import 'noticias_page.dart';
import 'portal_pf_page.dart';
import 'provas_page.dart';
import 'sobre_page.dart';
import 'torneios_page.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  ShooterProfile? _profile;
  List<Weapon> _weapons = [];
  List<HabitualityRecord> _habitualities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.dataVersion.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    DatabaseHelper.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = DatabaseHelper.instance;
    final p = await db.getProfile();
    final w = await db.getWeapons();
    final h = await db.getHabitualities();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _weapons = w;
      _habitualities = h;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalShots = _habitualities.fold<int>(0, (s, r) => s + r.ammoCount);
    final uniqueClubs = _habitualities.map((r) => r.clubName).toSet().length;

    final pistolCount = _habitualities
        .where((r) => r.weaponName.toLowerCase().contains('pistola'))
        .length;
    final shotgunCount = _habitualities
        .where((r) => r.weaponName.toLowerCase().contains('espingarda'))
        .length;
    final carbineCount = _habitualities
        .where((r) => r.weaponName.toLowerCase().contains('carabina'))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil do Atirador',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.amberGold.withValues(alpha: 0.2),
                      backgroundImage: (_profile?.photoPath.isNotEmpty == true &&
                              File(_profile!.photoPath).existsSync())
                          ? FileImage(File(_profile!.photoPath))
                          : null,
                      child: (_profile?.photoPath.isEmpty != false ||
                              !File(_profile!.photoPath).existsSync())
                          ? const Icon(
                              Icons.person_rounded,
                              color: AppTheme.amberGold,
                            )
                          : null,
                    ),
                    title: Text(
                      _profile?.fullName ?? 'Atirador',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'CPF: ${_profile?.cpf ?? '-'}\n'
                      'Nascimento: ${_profile?.birthDate.isNotEmpty == true ? _profile!.birthDate : '-'}\n'
                      'CR: ${_profile?.crNumber.isNotEmpty == true ? _profile!.crNumber : '-'}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.edit_rounded),
                    onTap: () async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditarPerfilPage(profile: _profile),
                        ),
                      );
                      if (updated == true) _load();
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Estatísticas — 12 meses',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EstatisticasPage(),
                        ),
                      ),
                      child: const Text('Ver mais >'),
                    ),
                  ],
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniStat(
                            label: 'Práticas', value: '${_habitualities.length}'),
                        _MiniStat(label: 'Disparos', value: '$totalShots'),
                        _MiniStat(
                            label: 'Armas', value: '${_weapons.length}'),
                        _MiniStat(label: 'Clubes', value: '$uniqueClubs'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Conquistas',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.1,
                  children: [
                    _AchievementTile(
                      title: 'Sou CAC',
                      unlocked: _profile != null,
                      progress: _profile != null ? 1.0 : 0.0,
                      icon: Icons.verified_user_rounded,
                    ),
                    _AchievementTile(
                      title: 'Arma no Cofre',
                      unlocked: _weapons.isNotEmpty,
                      progress: _weapons.isNotEmpty ? 1.0 : 0.0,
                      icon: Icons.lock_rounded,
                    ),
                    _AchievementTile(
                      title: 'Pistoleiro I',
                      unlocked: pistolCount >= 5,
                      progress: (pistolCount / 5).clamp(0.0, 1.0),
                      icon: Icons.shield_rounded,
                    ),
                    _AchievementTile(
                      title: 'Espingardeiro I',
                      unlocked: shotgunCount >= 5,
                      progress: (shotgunCount / 5).clamp(0.0, 1.0),
                      icon: Icons.track_changes_rounded,
                    ),
                    _AchievementTile(
                      title: 'Carabineiro I',
                      unlocked: carbineCount >= 5,
                      progress: (carbineCount / 5).clamp(0.0, 1.0),
                      icon: Icons.gps_fixed_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.badge_rounded),
                        title: const Text('Carteirinha do Atirador'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CarteirinhaPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.military_tech_rounded),
                        title: const Text('Gestão de Nível por Calibre'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GestaoNivelPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.emoji_events_rounded),
                        title: const Text('Torneios & Campeonatos'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TorneiosPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.inventory_2_rounded),
                        title: const Text('Controle de Munições (Estoque)'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MunicoesPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.sports_esports_rounded),
                        title: const Text('Estande Virtual (Jogos 1ª Pessoa)'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          showModalBottomSheet<void>(
                            context: context,
                            builder: (ctx) => SafeArea(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(
                                        Icons.track_changes_rounded),
                                    title: const Text(
                                        'Jogo 1: Estande Clássico (Alvos)'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const EstandeGamePage(),
                                        ),
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading:
                                        const Icon(Icons.gps_fixed_rounded),
                                    title: const Text(
                                        'Jogo 2: Arena Tática FPS (Duke/CS)'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const FpsArenaGamePage(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.assignment_turned_in_rounded),
                        title: const Text('Inscrições em Provas'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProvasPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.newspaper_rounded),
                        title: const Text('Notícias'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NoticiasPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.receipt_long_rounded),
                        title: const Text('Financeiro / Comanda do Clube'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FinanceiroPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.assignment_ind_rounded),
                        title: const Text('Solicitações de Despachante'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DespachantePage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.location_on_rounded),
                        title: const Text('Clubes e Entidades'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ClubesPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.account_balance_rounded),
                        title: const Text('Portal PF (gov.br)'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PortalPfPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.save_alt_rounded),
                        title: const Text('Backup & Relatórios (JSON / CSV)'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BackupRelatoriosPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.palette_rounded),
                        title: const Text('Tema do Aplicativo'),
                        trailing: DropdownButton<ThemeMode>(
                          value: ThemeController.mode.value,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('Sistema'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Claro'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Escuro'),
                            ),
                          ],
                          onChanged: (m) {
                            if (m != null) {
                              setState(() => ThemeController.setMode(m));
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.gradient_rounded),
                        title: const Text('Cor de Fundo (Degradê)'),
                        trailing: DropdownButton<AppBackgroundPreset>(
                          value: ThemeController.background.value,
                          underline: const SizedBox.shrink(),
                          items: AppBackgroundPreset.values
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.label,
                                      style: const TextStyle(fontSize: 13)),
                                ),
                              )
                              .toList(),
                          onChanged: (p) {
                            if (p != null) {
                              setState(() => ThemeController.setBackground(p));
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('Sobre o Aplicativo'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SobrePage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final String title;
  final bool unlocked;
  final double progress;
  final IconData icon;

  const _AchievementTile({
    required this.title,
    required this.unlocked,
    required this.progress,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? AppTheme.amberGold : Colors.grey;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            LinearProgressIndicator(
              value: progress,
              color: AppTheme.amberGold,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
            ),
          ],
        ),
      ),
    );
  }
}
