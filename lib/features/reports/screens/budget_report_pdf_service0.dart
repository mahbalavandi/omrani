import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/persian_pdf_text.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/utils/pdf_font_catalog.dart';
import 'package:tankhah/features/documents/screens/document_pdf_service.dart';

class BudgetReportPdfService {
  static Future<void> printReport({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final bytes = await buildReportPdf(rows: rows, settings: config);
    final export = await savePdfExport(
      bytes: bytes,
      fileName: 'گزارش-مانده-منابع-و-تعهدات.pdf',
    );
    await Printing.layoutPdf(
      name: export.file.uri.pathSegments.last,
      format:
          DocumentPdfService.pageFormatForKey(
            config['pdf.paper_size'],
          ).landscape,
      onLayout: (_) async => bytes,
    );
    await openPdfExport(
      export,
      openFolder: config['pdf.open_folder_after_export'] == 'true',
      openFile: config['pdf.open_file_after_export'] == 'true',
    );
    if (config['pdf.share_file'] == 'true') {
      await sharePdfExport(export);
    }
  }

  static Future<Uint8List> buildReportPdf({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    Future<pw.Font> loadFont(String key) async {
      final asset = documentPdfFontAssets[key];
      if (asset == null) {
        throw StateError('فونت PDF «$key» در فهرست فونت‌ها وجود ندارد.');
      }
      return pw.Font.ttf(await rootBundle.load(asset));
    }

    final headingFont = await loadFont(config['pdf.report.heading.font']!);
    final headerFont = await loadFont(config['pdf.report.table.header.font']!);
    final bodyFont = await loadFont(config['pdf.report.table.body.font']!);
    final summaryFont = await loadFont(config['pdf.report.summary.font']!);
    final headingSize =
        double.tryParse(config['pdf.report.heading.size'] ?? '') ?? 16;
    final headerSize =
        double.tryParse(config['pdf.report.table.header.size'] ?? '') ?? 8;
    final bodySize =
        double.tryParse(config['pdf.report.table.body.size'] ?? '') ?? 8;
    final summarySize =
        double.tryParse(config['pdf.report.summary.size'] ?? '') ?? 10;
    final amounts = intl.NumberFormat('#,###');
    final totalAllocated = rows.fold<double>(
      0,
      (sum, row) => sum + (row['total_allocated'] as num).toDouble(),
    );
    final totalConsumed = rows.fold<double>(
      0,
      (sum, row) => sum + (row['total_consumed'] as num).toDouble(),
    );
    final totalRemaining = rows.fold<double>(
      0,
      (sum, row) => sum + (row['remaining_balance'] as num).toDouble(),
    );
    final pdf = pw.Document();
    final headers = [
      'ردیف',
      'پروژه',
      'طرح',
      'منبع مالی',
      'فصل',
      'نوع پرداخت',
      'تخصیص‌یافته',
      'مصرف‌شده',
      'مانده',
    ];
    final tableRows = <List<String>>[
      for (var index = 0; index < rows.length; index++)
        [
          '${index + 1}',
          rows[index]['project_title']?.toString() ?? '',
          rows[index]['design_title']?.toString() ?? '',
          rows[index]['resource_title']?.toString() ?? '',
          rows[index]['fasl_title']?.toString() ?? '',
          rows[index]['payment_type_title']?.toString() ?? '',
          amounts.format(rows[index]['total_allocated']),
          amounts.format(rows[index]['total_consumed']),
          amounts.format(rows[index]['remaining_balance']),
        ],
    ];
    pdf.addPage(
      pw.MultiPage(
        pageFormat:
            DocumentPdfService.pageFormatForKey(
              config['pdf.paper_size'],
            ).landscape,
        margin: const pw.EdgeInsets.all(24),
        theme: pw.ThemeData.withFont(base: bodyFont, bold: headerFont),
        textDirection: pw.TextDirection.rtl,
        build:
            (context) => [
              pw.Center(
                child: persianPdfText(
                  'گزارش مانده منابع و تعهدات',
                  headingFont,
                  fontSize: headingSize,
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.SizedBox(height: 12),
              persianPdfText(
                'تخصیص‌یافته: ${amounts.format(totalAllocated)} ریال    '
                'مصرف‌شده: ${amounts.format(totalConsumed)} ریال    '
                'مانده: ${amounts.format(totalRemaining)} ریال',
                summaryFont,
                fontSize: summarySize,
              ),
              pw.SizedBox(height: 12),
              if (tableRows.isEmpty)
                pw.Center(
                  child: persianPdfText(
                    'برای فیلترهای انتخاب‌شده گزارشی وجود ندارد.',
                    bodyFont,
                    fontSize: bodySize,
                    textAlign: pw.TextAlign.center,
                  ),
                )
              else
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey600,
                    width: 0.4,
                  ),
                  columnWidths: const {
                    0: pw.FlexColumnWidth(1.2),
                    1: pw.FlexColumnWidth(1.2),
                    2: pw.FlexColumnWidth(1.2),
                    3: pw.FlexColumnWidth(1.5),
                    4: pw.FlexColumnWidth(1),
                    5: pw.FlexColumnWidth(1.5),
                    6: pw.FlexColumnWidth(2),
                    7: pw.FlexColumnWidth(2),
                    8: pw.FixedColumnWidth(32),
                  },
                  children: [
                    _tableRow(headers, headerFont, headerSize, isHeader: true),
                    for (var index = 0; index < tableRows.length; index++)
                      _tableRow(
                        tableRows[index],
                        bodyFont,
                        bodySize,
                        alternate: index.isOdd,
                      ),
                  ],
                ),
            ],
      ),
    );
    return pdf.save();
  }

  static pw.TableRow _tableRow(
    List<String> values,
    pw.Font font,
    double fontSize, {
    bool isHeader = false,
    bool alternate = false,
  }) {
    return pw.TableRow(
      decoration:
          isHeader
              ? const pw.BoxDecoration(color: PdfColors.grey300)
              : pw.BoxDecoration(
                color: alternate ? PdfColors.grey100 : PdfColors.white,
                border: pw.Border(
                  right: pw.BorderSide(
                    color: alternate ? PdfColors.indigo : PdfColors.teal,
                    width: 1.5,
                  ),
                ),
              ),
      children: [
        for (final value in values.reversed)
          pw.Padding(
            padding: const pw.EdgeInsets.all(4),
            child: persianPdfText(
              value,
              font,
              fontSize: fontSize,
              textAlign: pw.TextAlign.center,
            ),
          ),
      ],
    );
  }
}
