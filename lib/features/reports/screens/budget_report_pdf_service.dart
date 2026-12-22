import 'dart:typed_data';

import 'package:intl/intl.dart' as intl;
import 'package:pdf/pdf.dart';
import 'package:pdf_text_shaper/pdf_text_shaper.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/utils/pdf_runtime.dart';
import 'package:tankhah/core/utils/persian_pdf_text.dart';
import 'package:tankhah/features/documents/screens/document_pdf_service.dart';

class BudgetReportPdfService {
  BudgetReportPdfService._();

  static const _fileName = 'گزارش-مانده-منابع-و-تعهدات.pdf';

  static const _fontStyles = [
    'report.heading',
    'report.table.header',
    'report.table.body',
    'report.summary',
  ];

  static PdfPageFormat _landscapeFormat(Map<String, String> config) =>
      DocumentPdfService.pageFormatForKey(config['pdf.paper_size']).landscape;

  static Future<void> printReport({
    required PdfOutputAction action,
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final bytes = await buildReportPdf(rows: rows, settings: config);
    if (action == PdfOutputAction.share) {
      await sharePdfBytes(
        bytes: bytes,
        fileName: _fileName,
        subject: 'گزارش مانده منابع و تعهدات',
      );
      return;
    }

    await Printing.layoutPdf(
      name: _fileName,
      format: _landscapeFormat(config),
      onLayout: (_) async => bytes,
    );
  }

  static Future<Uint8List> buildReportPdf({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final fontBytes = await PdfFontStore.load({
      DocumentPdfService.defaultFontKey,
      for (final style in _fontStyles)
        config['pdf.$style.font'] ?? DocumentPdfService.defaultFontKey,
    });
    final request = _ReportRequest(
      config: Map<String, String>.of(config),
      fontBytes: fontBytes,
      rows: [for (final row in rows) Map<String, dynamic>.from(row)],
    );
    return runPdfJob(() => _render(request));
  }

  /// داخل Isolate اجرا می‌شود؛ فقط به داده‌های [request] دسترسی دارد.
  static Future<Uint8List> _render(_ReportRequest request) async {
    final fonts = {
      for (final entry in request.fontBytes.entries)
        entry.key: ShapedFont.fromBytes(entry.value, name: entry.key),
    };
    try {
      return await _renderWithFonts(request, fonts);
    } finally {
      for (final font in fonts.values) {
        font.dispose();
      }
    }
  }

  static Future<Uint8List> _renderWithFonts(
    _ReportRequest request,
    Map<String, ShapedFont> fonts,
  ) {
    final config = request.config;
    final t = PersianPdfText.fromConfig(config);
    ShapedFont font(String style) {
      final key =
          config['pdf.$style.font'] ?? DocumentPdfService.defaultFontKey;
      return fonts[key] ??
          (throw StateError('فونت PDF «$key» بارگذاری نشده است.'));
    }

    double size(String style, double fallback) =>
        double.tryParse(config['pdf.$style.size'] ?? '') ?? fallback;

    final headingFont = font('report.heading');
    final headerFont = font('report.table.header');
    final bodyFont = font('report.table.body');
    final summaryFont = font('report.summary');
    final headingSize = size('report.heading', 16);
    final headerSize = size('report.table.header', 8);
    final bodySize = size('report.table.body', 8);
    final summarySize = size('report.summary', 10);

    final amounts = intl.NumberFormat('#,###');
    num value(Map<String, dynamic> row, String key) => (row[key] as num?) ?? 0;

    var totalAllocated = 0.0;
    var totalConsumed = 0.0;
    var totalRemaining = 0.0;
    for (final row in request.rows) {
      totalAllocated += value(row, 'total_allocated');
      totalConsumed += value(row, 'total_consumed');
      totalRemaining += value(row, 'remaining_balance');
    }

    String text(Object? v) => v?.toString() ?? '';
    final tableRows = <List<String>>[
      for (var index = 0; index < request.rows.length; index++)
        [
          '${index + 1}',
          text(request.rows[index]['project_title']),
          text(request.rows[index]['design_title']),
          text(request.rows[index]['resource_title']),
          text(request.rows[index]['fasl_title']),
          text(request.rows[index]['payment_type_title']),
          amounts.format(value(request.rows[index], 'total_allocated')),
          amounts.format(value(request.rows[index], 'total_consumed')),
          amounts.format(value(request.rows[index], 'remaining_balance')),
        ],
    ];

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: _landscapeFormat(config),
        margin: const pw.EdgeInsets.all(24),
        theme: pw.ThemeData.withFont(
          base: bodyFont.pdfFont,
          bold: headerFont.pdfFont,
        ),
        textDirection: pw.TextDirection.rtl,
        // پیش‌فرض بسته ۲۰ صفحه است و برای گزارش‌های بزرگ خطای «Too many pages» می‌دهد
        maxPages: 2000,
        build: (context) => [
          pw.Center(
            child: t.text(
              'گزارش مانده منابع و تعهدات',
              headingFont,
              fontSize: headingSize,
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.SizedBox(height: 12),
          t.labelValue(
            [
              ('تخصیص\u200Cیافته', '${amounts.format(totalAllocated)} ریال'),
              ('مصرف\u200Cشده', '${amounts.format(totalConsumed)} ریال'),
              ('مانده', '${amounts.format(totalRemaining)} ریال'),
            ],
            labelFont: summaryFont,
            valueFont: summaryFont,
            labelSize: summarySize,
            valueSize: summarySize,
            pairGap: 24,
          ),
          pw.SizedBox(height: 12),
          if (tableRows.isEmpty)
            pw.Center(
              child: t.text(
                'برای فیلترهای انتخاب\u200Cشده گزارشی وجود ندارد.',
                bodyFont,
                fontSize: bodySize,
                textAlign: pw.TextAlign.center,
              ),
            )
          else
            t.table(
              headers: const [
                'ردیف',
                'پروژه',
                'طرح',
                'منبع مالی',
                'فصل',
                'نوع پرداخت',
                'تخصیص\u200Cیافته',
                'مصرف\u200Cشده',
                'مانده',
              ],
              rows: tableRows,
              // ترتیب منطقی (از راست به چپ)
              columnWidths: const [
                pw.FixedColumnWidth(32),
                pw.FlexColumnWidth(2),
                pw.FlexColumnWidth(2),
                pw.FlexColumnWidth(1.5),
                pw.FlexColumnWidth(1),
                pw.FlexColumnWidth(1.5),
                pw.FlexColumnWidth(1.2),
                pw.FlexColumnWidth(1.2),
                pw.FlexColumnWidth(1.2),
              ],
              headerFont: headerFont,
              headerSize: headerSize,
              bodyFont: bodyFont,
              bodySize: bodySize,
              borderWidth: 0.4,
              borderColor: PdfColors.grey600,
              stripedRows: true,
              repeatHeader: true, // سرستون در هر صفحه تکرار شود
            ),
        ],
      ),
    );
    return pdf.save();
  }
}

class _ReportRequest {
  const _ReportRequest({
    required this.config,
    required this.fontBytes,
    required this.rows,
  });

  final Map<String, String> config;
  final Map<String, Uint8List> fontBytes;
  final List<Map<String, dynamic>> rows;
}
