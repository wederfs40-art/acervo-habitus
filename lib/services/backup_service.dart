import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';

class BackupService {
  static Future<String> exportBackupZip() async {
    await DatabaseHelper.instance.closeDatabase();

    final dbFolder = await getDatabasesPath();
    final dbFile = File(p.join(dbFolder, 'acervo_habitus.db'));
    final appDir = await getApplicationDocumentsDirectory();
    final anexosDir = Directory(p.join(appDir.path, 'anexos'));

    final stamp = DateFormat('yyyyMMdd').format(DateTime.now());
    final tempDir = await getTemporaryDirectory();
    final zipPath =
        p.join(tempDir.path, 'backup_acervo_habitus_$stamp.zip');

    final encoder = ZipFileEncoder();
    encoder.create(zipPath);
    if (await dbFile.exists()) {
      await encoder.addFile(dbFile, 'acervo_habitus.db');
    }
    if (await anexosDir.exists()) {
      await encoder.addDirectory(anexosDir, includeDirName: true);
    }
    encoder.close();

    await Share.shareXFiles(
      [XFile(zipPath)],
      text: 'Backup Acervo & Habitus ($stamp)',
    );
    return zipPath;
  }

  static Future<void> restoreBackupZip(String zipPath) async {
    final bytes = await File(zipPath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final hasDb = archive.files.any((f) => f.name == 'acervo_habitus.db');
    if (!hasDb) {
      throw const FormatException(
        'Arquivo .zip inválido: banco acervo_habitus.db não encontrado.',
      );
    }

    await DatabaseHelper.instance.closeDatabase();
    final dbFolder = await getDatabasesPath();
    final appDir = await getApplicationDocumentsDirectory();

    for (final file in archive) {
      if (!file.isFile) continue;
      final data = file.content as List<int>;
      if (file.name == 'acervo_habitus.db') {
        final outDb = File(p.join(dbFolder, 'acervo_habitus.db'));
        await outDb.writeAsBytes(data, flush: true);
      } else if (file.name.startsWith('anexos/')) {
        final outFile = File(p.join(appDir.path, file.name));
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(data, flush: true);
      }
    }
  }
}
