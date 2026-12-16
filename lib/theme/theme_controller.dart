import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ThemeController {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);

  static Future<File> _themeFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'theme_mode.txt'));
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
    } catch (_) {}
  }

  static Future<void> setMode(ThemeMode newMode) async {
    mode.value = newMode;
    try {
      final file = await _themeFile();
      await file.writeAsString(newMode.name, flush: true);
    } catch (_) {}
  }
}
