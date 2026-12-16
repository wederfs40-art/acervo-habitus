import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

import '../data/database_helper.dart';
import '../models/models.dart';
import '../services/document_parser_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class DocumentosPage extends StatefulWidget {
  const DocumentosPage({super.key});

  @override
  State<DocumentosPage> createState() => _DocumentosPageState();
}

class _DocumentosPageState extends State<DocumentosPage> {
  final _db = DatabaseHelper.instance;
  List<ShooterDocument> _docs = [];
  List<Weapon> _weapons = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getDocuments();
    final weapons = await _db.getWeapons();
    if (!mounted) return;
    setState(() {
      _docs = items;
      _weapons = weapons;
      _loading = false;
    });
  }

  Future<void> _showAttachmentPreview(ShooterDocument doc) async {
    final path = doc.pdfPath;
    if (path.isEmpty || !File(path).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum anexo encontrado neste documento.')),
      );
      return;
    }

    await OpenFilex.open(path);
  }

  Future<void> _showAddModal() async {
    final titleCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String type = 'CR';
    DateTime? expirationDate;
    String anexoPath = '';
    bool runningOcr = false;

    Future<void> handleSelectedFile(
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
          if (ocr.registryNumber != null && numberCtrl.text.isEmpty) {
            numberCtrl.text = ocr.registryNumber!;
          }
          if (ocr.expirationDate != null && expirationDate == null) {
            expirationDate = ocr.expirationDate;
          }
          final extra = <String>[];
          if (ocr.caliber != null) extra.add('Calibre: ${ocr.caliber}');
          if (ocr.serialNumber != null) {
            extra.add('Série: ${ocr.serialNumber}');
          }
          if (extra.isNotEmpty && notesCtrl.text.isEmpty) {
            notesCtrl.text = extra.join(' • ');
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
                  'Novo Documento',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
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
                                  await handleSelectedFile(
                                    res.single.path!,
                                    setModalState,
                                  );
                                }
                              },
                        icon: const Icon(Icons.attach_file_rounded),
                        label: const Text('Anexar PDF/Imagem'),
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
                                  await handleSelectedFile(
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
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 4),
                  const Text(
                    'Lendo documento via OCR offline...',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
                if (anexoPath.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Anexo: ${p.basename(anexoPath)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Documento',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'CR', child: Text('CR')),
                    DropdownMenuItem(value: 'CRAF', child: Text('CRAF')),
                    DropdownMenuItem(
                        value: 'Guia de Tráfego',
                        child: Text('Guia de Tráfego')),
                    DropdownMenuItem(
                        value: 'Laudo Psicológico',
                        child: Text('Laudo Psicológico')),
                    DropdownMenuItem(
                        value: 'Filiação Clube',
                        child: Text('Filiação Clube')),
                    DropdownMenuItem(value: 'Outro', child: Text('Outro')),
                  ],
                  onChanged: (v) => setModalState(() => type = v ?? 'CR'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Weapon>(
                  decoration: const InputDecoration(
                    labelText: 'Vincular à Arma do Acervo (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  hint: Text(
                    _weapons.isEmpty
                        ? 'Nenhuma arma cadastrada no acervo'
                        : 'Selecione uma arma',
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
                        if (titleCtrl.text.trim().isEmpty) {
                          titleCtrl.text = '$type ${w.displayName}';
                        }
                        if (w.sigmaSinarm.isNotEmpty) {
                          numberCtrl.text = w.sigmaSinarm;
                        }
                        final info = <String>[];
                        if (w.serialNumber.isNotEmpty) {
                          info.add('Série: ${w.serialNumber}');
                        }
                        info.add('Calibre: ${w.caliber}');
                        notesCtrl.text = info.join(' • ');
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Descrição (ex: CRAF Glock G17)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Número do Documento / SIGMA',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Observações (Calibre / Série)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: expirationDate ??
                          DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime(2015),
                      lastDate: DateTime(2045),
                    );
                    if (picked != null) {
                      setModalState(() => expirationDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(
                    expirationDate == null
                        ? 'Selecionar Data de Vencimento'
                        : 'Vencimento: ${DateFormat('dd/MM/yyyy').format(expirationDate!)}',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final doc = ShooterDocument(
                      title: titleCtrl.text.trim(),
                      type: type,
                      number: numberCtrl.text.trim(),
                      issueDate: DateTime.now(),
                      expirationDate: expirationDate,
                      notes: notesCtrl.text.trim(),
                      pdfPath: anexoPath,
                    );
                    await _db.insertDocument(doc);
                    await NotificationService.scheduleDocumentAlerts(doc);
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Salvar Documento'),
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
          'Documentos',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo Documento'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _docs.isEmpty
              ? const Center(
                  child: Text('Nenhum documento cadastrado.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  itemCount: _docs.length,
                  itemBuilder: (context, index) {
                    final d = _docs[index];
                    final status = d.validityStatus;
                    final (label, color) = switch (status) {
                      DocumentValidityStatus.valid => (
                          'Válido',
                          AppTheme.statusValid
                        ),
                      DocumentValidityStatus.expiringSoon => (
                          'Vence em ${d.daysRemaining}d',
                          AppTheme.statusWarning
                        ),
                      DocumentValidityStatus.expired => (
                          'Vencido',
                          AppTheme.statusExpired
                        ),
                      DocumentValidityStatus.pending => (
                          'Sem validade',
                          AppTheme.slateMuted
                        ),
                    };

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.16),
                          child: Icon(Icons.description_rounded, color: color),
                        ),
                        title: Text(
                          d.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${d.type}${d.number.isNotEmpty ? ' • Nº ${d.number}' : ''}'
                          '${d.pdfPath.isNotEmpty ? ' • Anexo salvo' : ''}'
                          '${d.expirationDate != null ? '\nVence: ${DateFormat('dd/MM/yyyy').format(d.expirationDate!)}' : ''}',
                        ),
                        isThreeLine: d.expirationDate != null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (d.pdfPath.isNotEmpty)
                              IconButton(
                                tooltip: 'Visualizar anexo',
                                icon: const Icon(Icons.visibility_rounded),
                                onPressed: () => _showAttachmentPreview(d),
                              ),
                            Chip(
                              label: Text(
                                label,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              backgroundColor: color.withValues(alpha: 0.12),
                              side: BorderSide.none,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                if (d.id != null) {
                                  await _db.deleteDocument(d.id!);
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
