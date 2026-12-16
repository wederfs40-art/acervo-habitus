import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EstandeGamePage extends StatefulWidget {
  const EstandeGamePage({super.key});

  @override
  State<EstandeGamePage> createState() => _EstandeGamePageState();
}

class _EstandeGamePageState extends State<EstandeGamePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _targetX = 0.5;
  double _targetY = 0.45;
  double _vx = 0.006;
  int _score = 0;
  int _ammo = 15;
  String _lastHit = 'Toque no alvo para disparar';
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_tick);
    _controller.repeat();
  }

  void _tick() {
    if (!mounted || _ammo <= 0) return;
    setState(() {
      _targetX += _vx;
      if (_targetX > 0.85 || _targetX < 0.15) {
        _vx = -_vx;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details, Size size) {
    if (_ammo <= 0) return;
    final tx = _targetX * size.width;
    final ty = _targetY * size.height;
    final dx = details.localPosition.dx - tx;
    final dy = details.localPosition.dy - ty;
    final dist = sqrt(dx * dx + dy * dy);

    int gained = 0;
    String msg = 'Fora do alvo!';
    if (dist <= 18) {
      gained = 10;
      msg = 'MOSCA! +10 pts';
    } else if (dist <= 38) {
      gained = 5;
      msg = 'Bom tiro! +5 pts';
    } else if (dist <= 58) {
      gained = 2;
      msg = 'Acertou! +2 pts';
    }

    setState(() {
      _ammo -= 1;
      _score += gained;
      _lastHit = msg;
      if (gained > 0) {
        _targetY = 0.30 + _rng.nextDouble() * 0.30;
        _vx = (_vx.sign) * (0.005 + _rng.nextDouble() * 0.006);
      }
    });
  }

  void _reset() {
    setState(() {
      _score = 0;
      _ammo = 15;
      _targetX = 0.5;
      _targetY = 0.45;
      _lastHit = 'Novo carregador! Boa sorte.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101214),
      appBar: AppBar(
        backgroundColor: AppTheme.navyDeep,
        foregroundColor: Colors.white,
        title: const Text('Estande Virtual (1ª Pessoa)'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.exit_to_app_rounded, color: AppTheme.amberGold),
            label: const Text(
              'Sair',
              style: TextStyle(color: AppTheme.amberGold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppTheme.navySurface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pontos: $_score',
                  style: const TextStyle(
                    color: AppTheme.amberGold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _lastHit,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  'Munição: $_ammo',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return GestureDetector(
                  onTapDown: (d) => _onTapDown(d, size),
                  child: CustomPaint(
                    size: size,
                    painter: _RangePainter(_targetX, _targetY),
                  ),
                );
              },
            ),
          ),
          if (_ammo == 0)
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.amberGold,
                  foregroundColor: AppTheme.navyDeep,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _reset,
                icon: const Icon(Icons.refresh_rounded),
                label: Text('Fim da série ($_score pts) • Jogar Novamente'),
              ),
            ),
        ],
      ),
    );
  }
}

class _RangePainter extends CustomPainter {
  final double targetX;
  final double targetY;

  _RangePainter(this.targetX, this.targetY);

  @override
  void paint(Canvas canvas, Size size) {
    // Linhas de perspectiva do estande
    final lanePaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width * 0.3, size.height * 0.25),
      lanePaint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width * 0.7, size.height * 0.25),
      lanePaint,
    );

    // Alvo circular
    final center = Offset(targetX * size.width, targetY * size.height);
    canvas.drawCircle(center, 58, Paint()..color = Colors.white);
    canvas.drawCircle(center, 38, Paint()..color = AppTheme.navyDeep);
    canvas.drawCircle(center, 18, Paint()..color = AppTheme.amberGold);
    canvas.drawCircle(center, 5, Paint()..color = AppTheme.statusExpired);
  }

  @override
  bool shouldRepaint(covariant _RangePainter oldDelegate) =>
      oldDelegate.targetX != targetX || oldDelegate.targetY != targetY;
}
