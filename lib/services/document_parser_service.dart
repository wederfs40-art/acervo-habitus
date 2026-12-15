import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ParsedDocumentData {
  final String rawText;
  final String? registryNumber;
  final String? caliber;
  final String? serialNumber;
  final DateTime? expirationDate;
  final DateTime? eventDate;
  final String? clubName;
  final int? ammoCount;

  const ParsedDocumentData({
    required this.rawText,
    this.registryNumber,
    this.caliber,
    this.serialNumber,
    this.expirationDate,
    this.eventDate,
    this.clubName,
    this.ammoCount,
  });
}

class DocumentParserService {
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

  static bool isPdf(String path) => p.extension(path).toLowerCase() == '.pdf';

  static bool isImage(String path) {
    final ext = p.extension(path).toLowerCase();
    return ext == '.jpg' ||
        ext == '.jpeg' ||
        ext == '.png' ||
        ext == '.webp';
  }

  static Future<String> extractText(String filePath) async {
    if (isPdf(filePath)) {
      final bytes = await File(filePath).readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      try {
        return PdfTextExtractor(document).extractText();
      } finally {
        document.dispose();
      }
    }

    if (isImage(filePath)) {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final inputImage = InputImage.fromFilePath(filePath);
        final recognized = await recognizer.processImage(inputImage);
        return recognized.text;
      } finally {
        await recognizer.close();
      }
    }

    return '';
  }

  static Future<ParsedDocumentData> parseFile(String filePath) async {
    final text = await extractText(filePath);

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

    DateTime? latestDate;
    DateTime? firstDate;
    final dateMatches = RegExp(r'\b(\d{2}/\d{2}/\d{4})\b').allMatches(text);
    for (final m in dateMatches) {
      try {
        final parsed = DateFormat('dd/MM/yyyy').parseStrict(m.group(1)!);
        firstDate ??= parsed;
        if (latestDate == null || parsed.isAfter(latestDate)) {
          latestDate = parsed;
        }
      } catch (_) {}
    }

    final ammoMatch = RegExp(
      r'(\d{1,4})\s*(?:disparos?|tiros?|muni[çc][õo]es|cartuchos?)',
      caseSensitive: false,
    ).firstMatch(text);

    final clubMatch = RegExp(
      r'(?:CLUBE(?:\s+DE\s+TIRO)?[^\n]{2,50})',
      caseSensitive: false,
    ).firstMatch(text);

    return ParsedDocumentData(
      rawText: text,
      registryNumber: regMatch?.group(1),
      caliber: calMatch?.group(1),
      serialNumber: serialMatch?.group(1),
      expirationDate: latestDate,
      eventDate: firstDate,
      clubName: clubMatch?.group(0)?.trim(),
      ammoCount:
          ammoMatch != null ? int.tryParse(ammoMatch.group(1)!) : null,
    );
  }
}
