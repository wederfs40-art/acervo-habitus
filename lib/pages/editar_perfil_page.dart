import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class EditarPerfilPage extends StatefulWidget {
  final ShooterProfile? profile;

  const EditarPerfilPage({super.key, this.profile});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  late final TextEditingController _emailCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _cpfCtrl;
  late final TextEditingController _crCtrl;
  late final TextEditingController _birthCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _pinCtrl;
  late String _gender;
  late String _photoPath;
  late bool _biometricEnabled;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _emailCtrl = TextEditingController(text: p?.email ?? '');
    _nameCtrl = TextEditingController(text: p?.fullName ?? '');
    _cpfCtrl = TextEditingController(text: p?.cpf ?? '');
    _crCtrl = TextEditingController(text: p?.crNumber ?? '');
    _birthCtrl = TextEditingController(text: p?.birthDate ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _pinCtrl = TextEditingController(text: p?.accessPin ?? '');
    _gender = p?.gender ?? 'Masculino';
    _photoPath = p?.photoPath ?? '';
    _biometricEnabled = p?.biometricEnabled ?? true;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked != null && mounted) {
      setState(() => _photoPath = picked.path);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Tirar foto com a Câmera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Escolher da Galeria'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _cpfCtrl.dispose();
    _crCtrl.dispose();
    _birthCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _cpfCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome completo e CPF são obrigatórios.')),
      );
      return;
    }
    setState(() => _saving = true);
    await DatabaseHelper.instance.saveProfile(
      ShooterProfile(
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        cpf: _cpfCtrl.text.trim(),
        birthDate: _birthCtrl.text.trim(),
        crNumber: _crCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        gender: _gender,
        photoPath: _photoPath,
        biometricEnabled: _biometricEnabled,
        accessPin: _pinCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Editar seu perfil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: GestureDetector(
              onTap: _showPhotoOptions,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppTheme.amberGold.withValues(alpha: 0.2),
                    backgroundImage: _photoPath.isNotEmpty &&
                            File(_photoPath).existsSync()
                        ? FileImage(File(_photoPath))
                        : null,
                    child: _photoPath.isEmpty ||
                            !File(_photoPath).existsSync()
                        ? const Icon(
                            Icons.person_rounded,
                            size: 44,
                            color: AppTheme.amberGold,
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: AppTheme.amberGold,
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 16,
                        color: AppTheme.navyDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nome completo',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cpfCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'CPF',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _crCtrl,
            decoration: const InputDecoration(
              labelText: 'Certificado de Registro (CR)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _birthCtrl,
            readOnly: true,
            onTap: _pickBirthDate,
            decoration: InputDecoration(
              labelText: 'Data de Nascimento',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today_rounded),
                onPressed: _pickBirthDate,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Número de Telefone',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Selecione seu sexo',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Masculino', label: Text('Masculino')),
              ButtonSegment(value: 'Feminino', label: Text('Feminino')),
              ButtonSegment(value: 'Outro', label: Text('Outro')),
            ],
            selected: {_gender},
            onSelectionChanged: (s) => setState(() => _gender = s.first),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ativar bloqueio por biometria/padrão'),
            subtitle: const Text(
              'Exige digital, rosto ou padrão do celular ao abrir o app.',
            ),
            value: _biometricEnabled,
            onChanged: (v) => setState(() => _biometricEnabled = v),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _pinCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Senha / PIN de acesso local (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
