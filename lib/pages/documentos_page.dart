import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class DocumentosPage extends StatefulWidget {
  const DocumentosPage({super.key});

  @override
  State<DocumentosPage> createState() => _DocumentosPageState();
}

class _DocumentosPageState extends State<DocumentosPage> {
  final _db = DatabaseHelper.instance;
  List<ShooterDocument> _docs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _db.getDocuments();
    if (!mounted) return;
    setState(() {
      _docs = items;
      _loading = false;
    });
  }

  Future<void> _showAddModal() async {
    final titleCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    String type = 'CR';
    DateTime? expirationDate;
    String pdfPath = '';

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
                const SizedBox(height: 14),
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
                    labelText: 'Número do Documento',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate:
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
                OutlinedButton.icon(
                  onPressed: () async {
                    final res = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf'],
                    );
                    if (res != null && res.files.single.path != null) {
                      setModalState(() => pdfPath = res.files.single.path!);
                    }
                  },
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(
                    pdfPath.isEmpty
                        ? 'Anexar Documento (PDF)'
                        : 'PDF: ${p.basename(pdfPath)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    await _db.insertDocument(
                      ShooterDocument(
                        title: titleCtrl.text.trim(),
                        type: type,
                        number: numberCtrl.text.trim(),
                        issueDate: DateTime.now(),
                        expirationDate: expirationDate,
                        pdfPath: pdfPath,
                      ),
                    );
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
                          '${d.pdfPath.isNotEmpty ? ' • PDF anexado' : ''}'
                          '${d.expirationDate != null ? '\nVence: ${DateFormat('dd/MM/yyyy').format(d.expirationDate!)}' : ''}',
                        ),
                        isThreeLine: d.expirationDate != null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
