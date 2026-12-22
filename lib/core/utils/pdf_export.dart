import 'dart:io';
import 'dart:typed_data';

import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum PdfOutputAction { print, share }

class PdfExportResult {
  final File file;
  final Directory directory;

  const PdfExportResult({required this.file, required this.directory});
}

Directory? _cachedExportDirectory;

/// Path used by file-based PDF helpers and cached between export actions.
Future<Directory> _ensureExportDirectory() async {
  final cached = _cachedExportDirectory;
  if (cached != null && await cached.exists()) return cached;
  final documentsDirectory = await getApplicationDocumentsDirectory();
  final directory = Directory(
    p.join(documentsDirectory.path, 'financial_documents'),
  );
  await directory.create(recursive: true);
  return _cachedExportDirectory = directory;
}

/// Removes characters that are invalid in Windows and Android file names.
String _safeFileName(String fileName) {
  final cleaned = fileName
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '-')
      .trim();
  return cleaned.isEmpty ? 'document.pdf' : cleaned;
}

Future<PdfExportResult> savePdfExport({
  required Uint8List bytes,
  required String fileName,
}) async {
  final exportDirectory = await _ensureExportDirectory();
  final file = File(p.join(exportDirectory.path, _safeFileName(fileName)));
  await file.writeAsBytes(bytes, flush: true);
  return PdfExportResult(file: file, directory: exportDirectory);
}

Future<void> openPdfExport(
  PdfExportResult export, {
  required bool openFolder,
  required bool openFile,
}) async {
  if (openFolder) {
    final result = await OpenFilex.open(export.directory.path);
    if (result.type != ResultType.done) {
      throw StateError('باز کردن پوشه خروجی PDF ناموفق بود: ${result.message}');
    }
  }

  if (openFile) {
    final result = await OpenFilex.open(
      export.file.path,
      type: 'application/pdf',
    );
    if (result.type != ResultType.done) {
      throw StateError('باز کردن فایل PDF ناموفق بود: ${result.message}');
    }
  }
}

Future<void> sharePdfExport(PdfExportResult export) async {
  await SharePlus.instance.share(
    ShareParams(files: [XFile(export.file.path)], subject: 'فایل PDF مالی'),
  );
}

Future<void> sharePdfBytes({
  required Uint8List bytes,
  required String fileName,
  required String subject,
}) async {
  final safeName = _safeFileName(fileName);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
      fileNameOverrides: [safeName],
      subject: subject,
    ),
  );
}
