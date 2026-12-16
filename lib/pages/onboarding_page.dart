import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onCompleted;

  const OnboardingPage({super.key, required this.onCompleted});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _nameCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _birthCtrl = TextEditingController();
  final _crCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  int _step = 0;
  bool _saving = false;

  Future<void> _finish() async {
    if (_nameCtrl.text.trim().isEmpty || _cpfCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha Nome e CPF para continuar.')),
      );
      return;
    }
    if (_pinCtrl.text.trim().isNotEmpty &&
        _pinCtrl.text.trim() != _confirmPinCtrl.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As senhas informadas não coincidem.')),
      );
      return;
    }
    setState(() => _saving = true);
    await DatabaseHelper.instance.saveProfile(
      ShooterProfile(
        fullName: _nameCtrl.text.trim(),
        cpf: _cpfCtrl.text.trim(),
        birthDate: _birthCtrl.text.trim(),
        crNumber: _crCtrl.text.trim(),
        biometricEnabled: false,
        accessPin: _pinCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Configuração Inicial',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 2) {
            setState(() => _step += 1);
          } else {
            _finish();
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step -= 1);
        },
        controlsBuilder: (context, details) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              FilledButton(
                onPressed: _saving ? null : details.onStepContinue,
                child: Text(_step == 2 ? 'Concluir' : 'Continuar'),
              ),
              if (_step > 0) ...[
                const SizedBox(width: 12),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Voltar'),
                ),
              ],
            ],
          ),
        ),
        steps: [
          Step(
            title: const Text('Identificação do Atirador'),
            isActive: _step >= 0,
            content: Column(
              children: [
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome Completo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cpfCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CPF',
                    hintText: '000.000.000-00',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Nascimento e Registro (CR)'),
            isActive: _step >= 1,
            content: Column(
              children: [
                const SizedBox(height: 6),
                TextField(
                  controller: _birthCtrl,
                  keyboardType: TextInputType.datetime,
                  decoration: const InputDecoration(
                    labelText: 'Data de Nascimento',
                    hintText: 'DD/MM/AAAA',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _crCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Número do CR (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Segurança e Armazenamento Local'),
            isActive: _step >= 2,
            content: Column(
              children: [
                TextField(
                  controller: _pinCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Senha / PIN de acesso (opcional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _confirmPinCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar Senha / PIN',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  color: AppTheme.amberGold.withValues(alpha: 0.14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'Seus dados ficam salvos 100% offline neste dispositivo, sem anúncios ou envio para servidores externos.',
                      style: theme.textTheme.bodyMedium,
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
