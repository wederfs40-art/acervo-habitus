import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class _EnemyTarget {
  double x; // -1.0 a 1.0 (posição horizontal relativa)
  double depth; // 1.0 (longe) a 0.15 (perto)
  bool alive;
  _EnemyTarget(this.x, this.depth) : alive = true;
}

class FpsArenaGamePage extends StatefulWidget {
  const FpsArenaGamePage({super.key});

  @override
  State<FpsArenaGamePage> createState() => _FpsArenaGamePageState();
}

class _FpsArenaGamePageState extends State<FpsArenaGamePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;
  final _rng = Random();
  final List<_EnemyTarget> _enemies = [];
  double _aimX = 0.0; // -1.0 a 1.0
  int _score = 0;
  int _ammo = 20;
  int _wave = 1;
  bool _muzzleFlash = false;

  @override
  void initState() {
    super.initState();
    _spawnWave();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_update);
    _loop.repeat();
  }

  void _spawnWave() {
    _enemies.clear();
    for (int i = 0; i < 3 + _wave; i++) {
      _enemies.add(
        _EnemyTarget(
          (_rng.nextDouble() * 1.4) - 0.7,
          0.75 + _rng.nextDouble() * 0.25,
        ),
      );
    }
  }

  void _update() {
    if (!mounted || _ammo <= 0) return;
    setState(() {
      for (final e in _enemies) {
        if (!e.alive) continue;
        e.depth -= 0.0025 + (_wave * 0.0005);
        if (e.depth < 0.18) {
          e.depth = 0.95;
          e.x = (_rng.nextDouble() * 1.4) - 0.7;
        }
      }
      if (_enemies.every((e) => !e.alive)) {
        _wave += 1;
        _ammo += 10;
        _spawnWave();
      }
    });
  }

  void _shoot() {
    if (_ammo <= 0) return;
    setState(() {
      _ammo -= 1;
      _muzzleFlash = true;
      for (final e in _enemies) {
        if (!e.alive) continue;
        final hitWindow = 0.16 / e.depth;
        if ((e.x - _aimX).abs() <= hitWindow) {
          e.alive = false;
          _score += (25 / e.depth).round();
          break;
        }
      }
    });
    Future.delayed(const Duration(milliseconds: 90), () {
      if (mounted) setState(() => _muzzleFlash = false);
    });
  }

  void _restart() {
    setState(() {
      _score = 0;
      _ammo = 20;
      _wave = 1;
      _aimX = 0.0;
      _spawnWave();
    });
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0E),
      appBar: AppBar(
        backgroundColor: AppTheme.navyDeep,
        foregroundColor: Colors.white,
        title: const Text('Arena Tática FPS (1ª Pessoa)'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.exit_to_app_rounded, color: AppTheme.amberGold),
            label: const Text('Sair', style: TextStyle(color: AppTheme.amberGold)),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.navySurface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Onda $_wave',
                    style: const TextStyle(color: Colors.white70)),
                Text('Pontos: $_score',
                    style: const TextStyle(
                        color: AppTheme.amberGold,
                        fontWeight: FontWeight.w800)),
                Text('Munição: $_ammo',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              onHorizontalDragUpdate: (d) {
                setState(() {
                  _aimX = (_aimX - d.delta.dx * 0.005).clamp(-0.9, 0.9);
                });
              },
              child: CustomPaint(
                size: Size.infinite,
                painter: _FpsPainter(
                  aimX: _aimX,
                  enemies: _enemies,
                  muzzleFlash: _muzzleFlash,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            color: AppTheme.navyDeep,
            child: _ammo == 0
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.amberGold,
                      foregroundColor: AppTheme.navyDeep,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _restart,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('Fim de Jogo ($_score pts) • Jogar Novamente'),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => setState(
                                () => _aimX = (_aimX - 0.12).clamp(-0.9, 0.9)),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () => setState(
                                () => _aimX = (_aimX + 0.12).clamp(-0.9, 0.9)),
                            icon: const Icon(Icons.arrow_forward_rounded),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.statusExpired,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 14),
                        ),
                        onPressed: _shoot,
                        icon: const Icon(Icons.gps_fixed_rounded),
                        label: const Text('ATIRAR',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _FpsPainter extends CustomPainter {
  final double aimX;
  final List<_EnemyTarget> enemies;
  final bool muzzleFlash;

  _FpsPainter({
    required this.aimX,
    required this.enemies,
    required this.muzzleFlash,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final vanishX = cx - (aimX * size.width * 0.35);

    // Chão e teto em perspectiva 3D
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, cy),
      Paint()..color = const Color(0xFF14181D),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, cy, size.width, cy),
      Paint()..color = const Color(0xFF1E2228),
    );

    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1.2;
    for (int i = -4; i <= 4; i++) {
      canvas.drawLine(
        Offset(vanishX, cy),
        Offset(cx + i * (size.width * 0.25), size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(vanishX, cy),
        Offset(cx + i * (size.width * 0.25), 0),
        gridPaint,
      );
    }

    // Inimigos / Alvos táticos ordenados por profundidade
    final sorted = enemies.where((e) => e.alive).toList()
      ..sort((a, b) => b.depth.compareTo(a.depth));
    for (final e in sorted) {
      final scale = (1.0 - e.depth).clamp(0.15, 0.95);
      final ex = cx + (e.x - aimX) * size.width * 0.45 * (1.2 - e.depth);
      final ey = cy + (scale * 20);
      final w = 44 * scale + 14;
      final h = 95 * scale + 26;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(ex, ey), width: w, height: h),
          const Radius.circular(6),
        ),
        Paint()..color = AppTheme.statusExpired,
      );
      canvas.drawCircle(
        Offset(ex, ey - h * 0.32),
        w * 0.28,
        Paint()..color = AppTheme.amberGold,
      );
    }

    // Arma em 1ª pessoa na base
    final gunOffsetY = muzzleFlash ? 10.0 : 0.0;
    canvas.drawRect(
      Rect.fromLTWH(cx - 18, size.height - 85 + gunOffsetY, 36, 90),
      Paint()..color = const Color(0xFF2B2F36),
    );
    if (muzzleFlash) {
      canvas.drawCircle(
        Offset(cx, size.height - 92),
        22,
        Paint()..color = AppTheme.amberSoft.withValues(alpha: 0.85),
      );
    }

    // Mira central
    final crossPaint = Paint()
      ..color = AppTheme.amberSoft
      ..strokeWidth = 2;
    canvas.drawLine(Offset(cx - 12, cy), Offset(cx + 12, cy), crossPaint);
    canvas.drawLine(Offset(cx, cy - 12), Offset(cx, cy + 12), crossPaint);
  }

  @override
  bool shouldRepaint(covariant _FpsPainter oldDelegate) => true;
}
