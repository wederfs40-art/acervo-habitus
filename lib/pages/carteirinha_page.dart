import 'dart:io';

import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class CarteirinhaPage extends StatefulWidget {
  const CarteirinhaPage({super.key});

  @override
  State<CarteirinhaPage> createState() => _CarteirinhaPageState();
}

class _CarteirinhaPageState extends State<CarteirinhaPage> {
  ShooterProfile? _profile;
  ClubEntity? _mainClub;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    final p = await db.getProfile();
    final clubs = await db.getClubs();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _mainClub = clubs.isNotEmpty ? clubs.first : null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _profile?.photoPath.isNotEmpty == true &&
        File(_profile!.photoPath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Carteirinha do Atirador',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.navyDeep, AppTheme.navySurface],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.amberGold,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor:
                                  AppTheme.amberGold.withValues(alpha: 0.2),
                              backgroundImage: hasPhoto
                                  ? FileImage(File(_profile!.photoPath))
                                  : null,
                              child: !hasPhoto
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 36,
                                      color: AppTheme.amberGold,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ACERVO & HABITUS',
                                    style: TextStyle(
                                      color: AppTheme.amberGold,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _profile?.fullName ?? 'Atirador',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Divider(color: Colors.white24),
                        const SizedBox(height: 12),
                        _CardRow(label: 'CPF', value: _profile?.cpf ?? '-'),
                        _CardRow(
                          label: 'CR',
                          value: _profile?.crNumber.isNotEmpty == true
                              ? _profile!.crNumber
                              : '-',
                        ),
                        _CardRow(
                          label: 'Nascimento',
                          value: _profile?.birthDate.isNotEmpty == true
                              ? _profile!.birthDate
                              : '-',
                        ),
                        _CardRow(
                          label: 'Clube Principal',
                          value: _mainClub?.name ?? 'Não informado',
                        ),
                        if (_mainClub?.membershipNumber.isNotEmpty == true)
                          _CardRow(
                            label: 'Matrícula',
                            value: _mainClub!.membershipNumber,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CardRow extends StatelessWidget {
  final String label;
  final String value;

  const _CardRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
