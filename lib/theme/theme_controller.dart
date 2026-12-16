import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum AppBackgroundPreset {
  musgoAmarelo('Verde Musgo → Amarelo'),
  ctrec('CTREC (Grafite → Dourado)'),
  marinho('Azul-Marinho → Ardósia'),
  solido('Padrão Sólido');

  final String label;
  const AppBackgroundPreset(this.label);
}

class ThemeController {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);
  static final ValueNotifier<AppBackgroundPreset> background =
      ValueNotifier(AppBackgroundPreset.musgoAmarelo);

  static Future<File> _themeFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'theme_mode.txt'));
  }

  static Future<File> _bgFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'bg_preset.txt'));
  }

  static Future<void> init() async {
    try {
      final file = await _themeFile();
      if (await file.exists()) {
        final raw = (await file.readAsString()).trim();
        mode.value = switch (raw) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
      }
      final bg = await _bgFile();
      if (await bg.exists()) {
        final rawBg = (await bg.readAsString()).trim();
        background.value = AppBackgroundPreset.values.firstWhere(
          (e) => e.name == rawBg,
          orElse: () => AppBackgroundPreset.musgoAmarelo,
        );
      }
    } catch (_) {}
  }

  static Future<void> setMode(ThemeMode newMode) async {
    mode.value = newMode;
    try {
      final file = await _themeFile();
      await file.writeAsString(newMode.name, flush: true);
    } catch (_) {}
  }

  static Future<void> setBackground(AppBackgroundPreset preset) async {
    background.value = preset;
    try {
      final file = await _bgFile();
      await file.writeAsString(preset.name, flush: true);
    } catch (_) {}
  }

  static Gradient? currentGradient() {
    return switch (background.value) {
      AppBackgroundPreset.musgoAmarelo => const LinearGradient(
          colors: [Color(0xFF2E3D26), Color(0xFFB59410)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      AppBackgroundPreset.ctrec => const LinearGradient(
          colors: [Color(0xFF141414), Color(0xFF2B2512)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      AppBackgroundPreset.marinho => const LinearGradient(
          colors: [Color(0xFF0D1B2A), Color(0xFF243B55)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      AppBackgroundPreset.solido => null,
    };
  }
}
