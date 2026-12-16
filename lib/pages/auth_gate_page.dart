import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class AuthGatePage extends StatefulWidget {
  final Widget child;

  const AuthGatePage({super.key, required this.child});

  @override
  State<AuthGatePage> createState() => _AuthGatePageState();
}

class _AuthGatePageState extends State<AuthGatePage> {
  final _auth = LocalAuthentication();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  ShooterProfile? _profile;
  bool _authenticated = false;
  bool _checking = true;
  bool _showPasswordLogin = false;
  bool _rememberUser = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  Future<void> _initAuth() async {
    setState(() {
      _checking = true;
      _errorMsg = null;
    });
    final profile = await DatabaseHelper.instance.getProfile();
    _profile = profile;
    if (profile != null && _rememberUser) {
      _userCtrl.text =
          profile.cpf.isNotEmpty ? profile.cpf : profile.email;
    }

    if (profile == null) {
      if (mounted) {
        setState(() {
          _authenticated = true;
          _checking = false;
        });
      }
      return;
    }

    if (profile.biometricEnabled) {
      await _authenticateBiometric();
    } else if (profile.accessPin.isNotEmpty) {
      if (mounted) {
        setState(() {
          _showPasswordLogin = true;
          _checking = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _authenticated = true;
          _checking = false;
        });
      }
    }
  }

  Future<void> _authenticateBiometric() async {
    setState(() {
      _checking = true;
      _errorMsg = null;
    });
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported && !canCheck) {
        if (mounted) {
          setState(() {
            _authenticated = _profile?.accessPin.isEmpty ?? true;
            _showPasswordLogin = _profile?.accessPin.isNotEmpty ?? false;
            _checking = false;
          });
        }
        return;
      }

      final ok = await _auth.authenticate(
        localizedReason:
            'Confirme sua identidade para acessar o Acervo & Habitus',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      if (mounted) {
        setState(() {
          _authenticated = ok;
          _checking = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _authenticated = false;
          _checking = false;
        });
      }
    }
  }

  void _loginWithPassword() {
    final p = _profile;
    if (p == null) return;
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final userMatches =
        user.isEmpty || user == p.cpf || user == p.email || user == p.fullName;
    if (userMatches && pass == p.accessPin) {
      setState(() {
        _authenticated = true;
        _errorMsg = null;
      });
    } else {
      setState(() => _errorMsg = 'Usuário ou senha inválidos.');
    }
  }

  void _showRecoverPasswordDialog() {
    final p = _profile;
    if (p == null) return;
    final cpfCtrl = TextEditingController();
    final birthCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recuperar Senha'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cpfCtrl,
              decoration: const InputDecoration(
                labelText: 'Confirme seu CPF',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: birthCtrl,
              decoration: const InputDecoration(
                labelText: 'Data de Nascimento (DD/MM/AAAA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newPinCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Nova Senha / PIN',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (cpfCtrl.text.trim() == p.cpf &&
                  birthCtrl.text.trim() == p.birthDate &&
                  newPinCtrl.text.trim().isNotEmpty) {
                final updated = ShooterProfile(
                  id: p.id,
                  fullName: p.fullName,
                  email: p.email,
                  cpf: p.cpf,
                  birthDate: p.birthDate,
                  crNumber: p.crNumber,
                  phone: p.phone,
                  gender: p.gender,
                  photoPath: p.photoPath,
                  biometricEnabled: p.biometricEnabled,
                  accessPin: newPinCtrl.text.trim(),
                );
                await DatabaseHelper.instance.saveProfile(updated);
                _profile = updated;
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  setState(() => _errorMsg = null);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Senha redefinida com sucesso!')),
                  );
                }
              }
            },
            child: const Text('Redefinir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) return widget.child;

    if (_showPasswordLogin) {
      return Scaffold(
        backgroundColor: AppTheme.navyDeep,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      _errorMsg != null
                          ? 'assets/images/auth_failed_mascot.jpg'
                          : 'assets/images/auth_welcome_mascot.jpg',
                      height: 170,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Acervo & Habitus',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _userCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'CPF ou E-mail',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Senha / PIN',
                    border: OutlineInputBorder(),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _rememberUser,
                  onChanged: (v) =>
                      setState(() => _rememberUser = v ?? true),
                  title: const Text(
                    'Lembrar usuário (digitar apenas a senha)',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMsg!,
                    style: const TextStyle(color: AppTheme.statusExpired),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.amberGold,
                    foregroundColor: AppTheme.navyDeep,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _loginWithPassword,
                  child: const Text(
                    'Entrar',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: _showRecoverPasswordDialog,
                  child: const Text('Esqueci minha senha'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.navyDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/auth_failed_mascot.jpg',
                  height: 220,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Falha na autenticação',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.statusExpired,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Não foi possível validar sua biometria/senha. Clique no botão abaixo para tentar novamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              if (_profile?.accessPin.isNotEmpty == true)
                TextButton(
                  onPressed: () => setState(() => _showPasswordLogin = true),
                  child: const Text('Entrar com usuário e senha'),
                ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.amberGold,
                    foregroundColor: AppTheme.navyDeep,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _checking ? null : _authenticateBiometric,
                  child: _checking
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Tentar novamente',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
