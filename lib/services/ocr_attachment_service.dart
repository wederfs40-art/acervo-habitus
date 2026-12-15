import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DocumentOcrResult {
  final String rawText;
  final String? registryNumber;
  final String? caliber;
  final String? serialNumber;
  final DateTime? expirationDate;

  const DocumentOcrResult({
    required this.rawText,
    this.registryNumber,
    this.caliber,
    this.serialNumber,
    this.expirationDate,
  });
}

class HabitualityOcrResult {
  final String rawText;
  final DateTime? date;
  final String? clubName;
  final int? ammoCount;

  const HabitualityOcrResult({
    required this.rawText,
    this.date,
    this.clubName,
    this.ammoCount,
  });
}

class OcrAttachmentService {
  static Future<String> saveLocalCopy(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final attachDir = Directory(p.join(appDir.path, 'anexos'));
    if (!await attachDir.exists()) {
      await attachDir.create(recursive: true);
    }
    final ext = p.extension(sourcePath);
    final fileName = 'anexo_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(attachDir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  static bool isImagePath(String path) {
    final ext = p.extension(path).toLowerCase();
    return ext == '.jpg' ||
        ext == '.jpeg' ||
        ext == '.png' ||
        ext == '.webp';
  }

  static Future<String> extractTextFromImage(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      return recognized.text;
    } finally {
      await recognizer.close();
    }
  }

  static Future<DocumentOcrResult> analyzeDocumentImage(
      String imagePath) async {
    final text = await extractTextFromImage(imagePath);

    final regMatch = RegExp(
      r'(?:SIGMA|CR|CRAF|REGISTRO|N[º°]?)\s*[:\-]?\s*([A-Z0-9\-\./]{4,20})',
      caseSensitive: false,
    ).firstMatch(text);

    final calMatch = RegExp(
      r'(\b9\s*x\s*19\s*mm\b|\b9mm\b|\b\.?380\b|\b\.?40\b|\b\.?45\b|\b\.?38\b|\b\.?22\s*LR\b|\b12\s*GA\b|\b5\.56\b|\b7\.62\b)',
      caseSensitive: false,
    ).firstMatch(text);

    final serialMatch = RegExp(
      r'(?:S[ÉE]RIE|SERIAL)\s*[:\-]?\s*([A-Z0-9\-]{4,18})',
      caseSensitive: false,
    ).firstMatch(text);

    DateTime? expDate;
    final dateMatches = RegExp(r'\b(\d{2}/\d{2}/\d{4})\b').allMatches(text);
    for (final m in dateMatches) {
      try {
        final parsed = DateFormat('dd/MM/yyyy').parseStrict(m.group(1)!);
        if (expDate == null || parsed.isAfter(expDate)) {
          expDate = parsed;
        }
      } catch (_) {}
    }

    return DocumentOcrResult(
      rawText: text,
      registryNumber: regMatch?.group(1),
      caliber: calMatch?.group(1),
      serialNumber: serialMatch?.group(1),
      expirationDate: expDate,
    );
  }

  static Future<HabitualityOcrResult> analyzeHabitualityImage(
      String imagePath) async {
    final text = await extractTextFromImage(imagePath);

    DateTime? date;
    final dateMatch = RegExp(r'\b(\d{2}/\d{2}/\d{4})\b').firstMatch(text);
    if (dateMatch != null) {
      try {
        date = DateFormat('dd/MM/yyyy').parseStrict(dateMatch.group(1)!);
      } catch (_) {}
    }

    int? ammo;
    final ammoMatch = RegExp(
      r'(\d{1,4})\s*(?:disparos?|tiros?|muni[çc][õo]es|cartuchos?)',
      caseSensitive: false,
    ).firstMatch(text);
    if (ammoMatch != null) {
      ammo = int.tryParse(ammoMatch.group(1)!);
    }

    String? club;
    final clubMatch = RegExp(
      r'(?:CLUBE(?:\s+DE\s+TIRO)?[^\n]{2,50})',
      caseSensitive: false,
    ).firstMatch(text);
    if (clubMatch != null) {
      club = clubMatch.group(0)?.trim();
    }

    return HabitualityOcrResult(
      rawText: text,
      date: date,
      clubName: club,
      ammoCount: ammo,
    );
  }
}
