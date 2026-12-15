import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'backup_relatorios_page.dart';
import 'clubes_page.dart';
import 'estatisticas_page.dart';
import 'portal_pf_page.dart';

class ResumoPage extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const ResumoPage({super.key, required this.onNavigateTab});

  @override
  State<ResumoPage> createState() => _ResumoPageState();
}

class _ResumoPageState extends State<ResumoPage> {
  final _db = DatabaseHelper.instance;
  List<Weapon> _weapons = [];
  List<ShooterDocument> _documents = [];
  List<HabitualityRecord> _habitualities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final weapons = await _db.getWeapons();
    final docs = await _db.getDocuments();
    final habs = await _db.getHabitualities();
    if (!mounted) return;
    setState(() {
      _weapons = weapons;
      _documents = docs;
      _habitualities = habs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiredDocs = _documents
        .where((d) => d.validityStatus == DocumentValidityStatus.expired)
        .toList();
    final expiringDocs = _documents
        .where((d) => d.validityStatus == DocumentValidityStatus.expiringSoon)
        .toList();
    final totalShots = _habitualities.fold<int>(0, (s, r) => s + r.ammoCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Acervo & Habitus',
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
          IconButton(
            tooltip: 'Clubes e Entidades',
            icon: const Icon(Icons.location_on_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ClubesPage()),
            ),
          ),
          IconButton(
            tooltip: 'Backup e Relatórios',
            icon: const Icon(Icons.save_alt_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BackupRelatoriosPage(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildAlertsSection(theme, expiredDocs, expiringDocs),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EstatisticasPage(),
                            ),
                          ),
                          icon: const Icon(Icons.bar_chart_rounded),
                          label: const Text('Estatísticas'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ClubesPage(),
                            ),
                          ),
                          icon: const Icon(Icons.location_on_rounded),
                          label: const Text('Clubes'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PortalPfPage(),
                      ),
                    ),
                    icon: const Icon(Icons.account_balance_rounded),
                    label: const Text('Consultar Processos no Portal PF (gov.br)'),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Visão Geral',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _KpiCard(
                        icon: Icons.shield_rounded,
                        label: 'Armas no Acervo',
                        value: '${_weapons.length}',
                        onTap: () => widget.onNavigateTab(1),
                      ),
                      _KpiCard(
                        icon: Icons.folder_copy_rounded,
                        label: 'Documentos',
                        value: '${_documents.length}',
                        onTap: () => widget.onNavigateTab(2),
                      ),
                      _KpiCard(
                        icon: Icons.track_changes_rounded,
                        label: 'Treinos / Provas',
                        value: '${_habitualities.length}',
                        onTap: () => widget.onNavigateTab(3),
                      ),
                      _KpiCard(
                        icon: Icons.bolt_rounded,
                        label: 'Disparos Totais',
                        value: '$totalShots',
                        accent: AppTheme.amberGold,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EstatisticasPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Últimos Treinos',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigateTab(3),
                        child: const Text('Ver todos'),
                      ),
                    ],
                  ),
                  if (_habitualities.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Nenhum treino registrado ainda. Use a aba Treinos para lançar sua habitualidade.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._habitualities.take(3).map(
                          (h) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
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
                                '${h.weaponName} (${h.caliber})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${h.clubName} • ${DateFormat('dd/MM/yyyy').format(h.dateTime)}',
                              ),
                              trailing: Chip(
                                label: Text('${h.ammoCount} disp.'),
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildAlertsSection(
    ThemeData theme,
    List<ShooterDocument> expired,
    List<ShooterDocument> expiring,
  ) {
    if (expired.isEmpty && expiring.isEmpty) {
      return Card(
        color: AppTheme.statusValid.withValues(alpha: 0.12),
        child: ListTile(
          leading: const Icon(
            Icons.verified_rounded,
            color: AppTheme.statusValid,
          ),
          title: const Text(
            'Documentação em dia',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: const Text(
            'Nenhum documento vencido ou próximo do vencimento (60 dias).',
          ),
          onTap: () => widget.onNavigateTab(2),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expired.isNotEmpty)
          Card(
            color: AppTheme.statusExpired.withValues(alpha: 0.14),
            child: ListTile(
              leading: const Icon(
                Icons.error_rounded,
                color: AppTheme.statusExpired,
              ),
              title: Text(
                '${expired.length} documento(s) vencido(s)',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.statusExpired,
                ),
              ),
              subtitle: Text(
                expired.map((e) => e.title).join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => widget.onNavigateTab(2),
            ),
          ),
        if (expiring.isNotEmpty)
          Card(
            color: AppTheme.statusWarning.withValues(alpha: 0.14),
            child: ListTile(
              leading: const Icon(
                Icons.warning_amber_rounded,
                color: AppTheme.statusWarning,
              ),
              title: Text(
                '${expiring.length} documento(s) a vencer em breve',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.statusWarning,
                ),
              ),
              subtitle: Text(
                expiring
                    .map((e) => '${e.title} (${e.daysRemaining}d)')
                    .join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => widget.onNavigateTab(2),
            ),
          ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accent;
  final VoidCallback onTap;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = accent ?? theme.colorScheme.primary;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 26),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
