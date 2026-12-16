import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../services/backup_service.dart';

class BackupRelatoriosPage extends StatefulWidget {
  const BackupRelatoriosPage({super.key});

  @override
  State<BackupRelatoriosPage> createState() => _BackupRelatoriosPageState();
}

class _BackupRelatoriosPageState extends State<BackupRelatoriosPage> {
  final _db = DatabaseHelper.instance;
  bool _busy = false;
  String? _lastExportPath;

  Future<void> _exportJsonBackup() async {
    setState(() => _busy = true);
    try {
      final profile = await _db.getProfile();
      final clubs = await _db.getClubs();
      final weapons = await _db.getWeapons();
      final docs = await _db.getDocuments();
      final habs = await _db.getHabitualities();

      final payload = {
        'version': 1,
        'exported_at': DateTime.now().toIso8601String(),
        'profile': profile?.toMap(),
        'clubs': clubs.map((e) => e.toMap()).toList(),
        'weapons': weapons.map((e) => e.toMap()).toList(),
        'documents': docs.map((e) => e.toMap()).toList(),
        'habitualities': habs.map((e) => e.toMap()).toList(),
      };

      final jsonStr = const JsonEncoder.withIndent('  ').convert(payload);
      await Clipboard.setData(ClipboardData(text: jsonStr));

      final dir = Directory.systemTemp;
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${dir.path}/acervo_habitus_backup_$stamp.json');
      await file.writeAsString(jsonStr);

      if (!mounted) return;
      setState(() => _lastExportPath = file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Backup JSON copiado para a área de transferência e salvo localmente.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportHabitualityCsv() async {
    setState(() => _busy = true);
    try {
      final habs = await _db.getHabitualities();
      final buffer = StringBuffer();
      buffer.writeln(
          'Data,Modalidade,Clube,Localizacao,Arma,Calibre,Disparos,ArmaDoClube');
      for (final h in habs) {
        final date = DateFormat('dd/MM/yyyy').format(h.dateTime);
        buffer.writeln(
          '"$date","${h.modality}","${h.clubName}","${h.locationLabel}","${h.weaponName}","${h.caliber}",${h.ammoCount},${h.isClubWeapon ? "Sim" : "Nao"}',
        );
      }

      final csv = buffer.toString();
      await Clipboard.setData(ClipboardData(text: csv));

      final dir = Directory.systemTemp;
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${dir.path}/habitualidades_$stamp.csv');
      await file.writeAsString(csv);

      if (!mounted) return;
      setState(() => _lastExportPath = file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Relatório CSV copiado para a área de transferência e salvo localmente.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportHabitualityPdf() async {
    setState(() => _busy = true);
    try {
      final profile = await _db.getProfile();
      final habs = await _db.getHabitualities();
      final doc = PdfDocument();
      final page = doc.pages.add();
      final fontTitle = PdfStandardFont(PdfFontFamily.helvetica, 16,
          style: PdfFontStyle.bold);
      final fontBody = PdfStandardFont(PdfFontFamily.helvetica, 10);

      double y = 10;
      page.graphics.drawString(
        'Relatório de Habitualidade - Acervo & Habitus',
        fontTitle,
        bounds: Rect.fromLTWH(0, y, 500, 24),
      );
      y += 28;
      if (profile != null) {
        page.graphics.drawString(
          'Atirador: ${profile.fullName} | CPF: ${profile.cpf} | CR: ${profile.crNumber}',
          fontBody,
          bounds: Rect.fromLTWH(0, y, 500, 18),
        );
        y += 22;
      }

      for (final h in habs) {
        if (y > 740) break;
        final date = DateFormat('dd/MM/yyyy HH:mm').format(h.dateTime);
        page.graphics.drawString(
          '$date | ${h.modality} | ${h.clubName} | ${h.weaponName} (${h.caliber}) | ${h.ammoCount} disp.',
          fontBody,
          bounds: Rect.fromLTWH(0, y, 510, 16),
        );
        y += 16;
      }

      final bytes = await doc.save();
      doc.dispose();
      final dir = await getApplicationDocumentsDirectory();
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${dir.path}/habitualidades_$stamp.pdf');
      await file.writeAsBytes(bytes, flush: true);

      if (!mounted) return;
      setState(() => _lastExportPath = file.path);
      await OpenFilex.open(file.path);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importJsonDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar Backup JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Cole aqui o conteúdo do backup JSON...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Importar'),
          ),
        ],
      ),
    );

    if (ok != true || ctrl.text.trim().isEmpty) return;

    setState(() => _busy = true);
    try {
      final data = jsonDecode(ctrl.text.trim()) as Map<String, dynamic>;
      if (data['clubs'] is List) {
        for (final item in data['clubs'] as List) {
          final map = Map<String, dynamic>.from(item as Map)..remove('id');
          await _db.insertClub(ClubEntity.fromMap(map));
        }
      }
      if (data['weapons'] is List) {
        for (final item in data['weapons'] as List) {
          final map = Map<String, dynamic>.from(item as Map)..remove('id');
          await _db.insertWeapon(Weapon.fromMap(map));
        }
      }
      if (data['documents'] is List) {
        for (final item in data['documents'] as List) {
          final map = Map<String, dynamic>.from(item as Map)..remove('id');
          await _db.insertDocument(ShooterDocument.fromMap(map));
        }
      }
      if (data['habitualities'] is List) {
        for (final item in data['habitualities'] as List) {
          final map = Map<String, dynamic>.from(item as Map)..remove('id');
          await _db.insertHabituality(HabitualityRecord.fromMap(map));
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dados importados com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao importar JSON: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Backup & Relatórios',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.archive_rounded),
              title: const Text('Exportar Backup Completo (.zip)'),
              subtitle: const Text(
                'Compacta banco SQLite + anexos e abre compartilhamento.',
              ),
              onTap: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      try {
                        final path = await BackupService.exportBackupZip();
                        if (mounted) setState(() => _lastExportPath = path);
                      } finally {
                        if (mounted) setState(() => _busy = false);
                      }
                    },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.unarchive_rounded),
              title: const Text('Restaurar Backup (.zip)'),
              subtitle: const Text(
                'Seleciona um arquivo .zip para restaurar banco e anexos.',
              ),
              onTap: _busy
                  ? null
                  : () async {
                      final res = await FilePicker.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['zip'],
                      );
                      if (res.isEmpty || res.single.path == null) return;
                      setState(() => _busy = true);
                      try {
                        await BackupService.restoreBackupZip(
                            res.single.path!);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Backup restaurado com sucesso!'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erro ao restaurar: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _busy = false);
                      }
                    },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.download_rounded),
              title: const Text('Exportar Backup Completo (JSON)'),
              subtitle: const Text(
                'Salva perfil, clubes, acervo, documentos e habitualidades.',
              ),
              onTap: _busy ? null : _exportJsonBackup,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.upload_rounded),
              title: const Text('Importar Backup (JSON)'),
              subtitle: const Text('Restaura dados a partir de um JSON colado.'),
              onTap: _busy ? null : _importJsonDialog,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.table_chart_rounded),
              title: const Text('Exportar Relatório de Habitualidade (CSV)'),
              subtitle: const Text(
                'Gera planilha compatível com Excel/Google Sheets.',
              ),
              onTap: _busy ? null : _exportHabitualityCsv,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded),
              title: const Text('Exportar Relatório de Habitualidade (PDF)'),
              subtitle: const Text(
                'Gera PDF formatado pronto para impressão ou envio.',
              ),
              onTap: _busy ? null : _exportHabitualityPdf,
            ),
          ),
          if (_lastExportPath != null) ...[
            const SizedBox(height: 16),
            Text(
              'Último arquivo salvo:\n$_lastExportPath',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
