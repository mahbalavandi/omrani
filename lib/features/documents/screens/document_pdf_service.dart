import 'dart:math' as math;
import 'dart:typed_data';

import 'package:intl/intl.dart' as intl;
import 'package:pdf/pdf.dart';
import 'package:pdf_text_shaper/pdf_text_shaper.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/utils/pdf_runtime.dart';
import 'package:tankhah/core/utils/persian_pdf_text.dart';

class DocumentPaperSize {
  final String key;
  final String label;
  final PdfPageFormat format;

  const DocumentPaperSize(this.key, this.label, this.format);
}

class DocumentPdfService {
  DocumentPdfService._();

  static const paperSizes = [
    DocumentPaperSize('a4', 'A4 (پیش‌فرض)', PdfPageFormat.a4),
    DocumentPaperSize('a3', 'A3', PdfPageFormat.a3),
    DocumentPaperSize('a5', 'A5', PdfPageFormat.a5),
    DocumentPaperSize('letter', 'Letter', PdfPageFormat.letter),
    DocumentPaperSize('legal', 'Legal', PdfPageFormat.legal),
  ];

  static const defaultFontKey = 'vazirmatn';

  /// فقط فونت‌هایی که این سند واقعاً استفاده می‌کند بارگذاری می‌شود.
  static const _fontStyles = [
    'cover.document_heading',
    'cover.addressee',
    'cover.greeting',
    'cover.label',
    'cover.value',
    'cover.table.header',
    'cover.table.body',
    'estimate.document_heading',
    'estimate.heading',
    'estimate.label',
    'estimate.value',
    'estimate.addressee',
    'estimate.greeting',
    'estimate.deputy_addressee',
    'estimate.deputy_greeting',
    'estimate.table.header',
    'estimate.table.body',
  ];

  static PdfPageFormat pageFormatForKey(String? key) {
    for (final size in paperSizes) {
      if (size.key == key) return size.format;
    }
    return PdfPageFormat.a4;
  }

  static String documentPdfFileName(String docDate, String docNumber) {
    final dateParts = normalizeDigits(docDate).split('/');
    if (dateParts.length != 3 ||
        dateParts.any((part) => int.tryParse(part) == null)) {
      throw FormatException('تاریخ سند برای نام فایل PDF معتبر نیست.', docDate);
    }
    final date = [
      dateParts[0],
      dateParts[1].padLeft(2, '0'),
      dateParts[2].padLeft(2, '0'),
    ].join();
    final number = normalizeDigits(docNumber.trim()).padLeft(3, '0');
    return '$date-$number.pdf';
  }

  static Future<void> printAccountingDocument({
    required PdfOutputAction action,
    required String fiscalYear,
    required String docNumber,
    required String docDate,
    required String personName,
    required String nationalId,
    required String bankName,
    required String accountNumber,
    required String shebaNumber,
    required String description,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> signatures,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    // اعتبارسنجی نام فایل قبل از کار سنگین تا خطا زودتر برگردد
    final fileName = documentPdfFileName(docDate, docNumber);

    final pdfBytes = await buildAccountingDocument(
      fiscalYear: fiscalYear,
      docNumber: docNumber,
      docDate: docDate,
      personName: personName,
      nationalId: nationalId,
      bankName: bankName,
      accountNumber: accountNumber,
      shebaNumber: shebaNumber,
      description: description,
      items: items,
      signatures: signatures,
      settings: config,
    );
    if (action == PdfOutputAction.share) {
      await sharePdfBytes(
        bytes: pdfBytes,
        fileName: fileName,
        subject: 'سند مالی $docNumber',
      );
      return;
    }

    await Printing.layoutPdf(
      name: fileName,
      format: pageFormatForKey(config['pdf.paper_size']),
      onLayout: (_) async => pdfBytes,
    );
  }

  static Future<Uint8List> buildAccountingDocument({
    required String fiscalYear,
    required String docNumber,
    required String docDate,
    required String personName,
    required String nationalId,
    required String bankName,
    required String accountNumber,
    required String shebaNumber,
    required String description,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> signatures,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final fontKeys = {
      defaultFontKey,
      for (final style in _fontStyles)
        config['pdf.$style.font'] ?? defaultFontKey,
    };
    final fontBytes = await PdfFontStore.load(fontKeys);

    final request = _AccountingPdfRequest(
      config: Map<String, String>.of(config),
      fontBytes: fontBytes,
      fiscalYear: fiscalYear,
      docNumber: docNumber,
      docDate: docDate,
      personName: personName,
      nationalId: nationalId,
      bankName: bankName,
      accountNumber: accountNumber,
      shebaNumber: shebaNumber,
      description: description,
      // کپی ساده تا مطمئن باشیم به Isolate قابل ارسال است
      items: [for (final item in items) Map<String, dynamic>.from(item)],
      signatures: [
        for (final signature in signatures)
          Map<String, dynamic>.from(signature),
      ],
    );
    return runPdfJob(() => _AccountingPdfBuilder(request).build());
  }
}

/// همهٔ فیلدها قابل ارسال به Isolate هستند.
class _AccountingPdfRequest {
  const _AccountingPdfRequest({
    required this.config,
    required this.fontBytes,
    required this.fiscalYear,
    required this.docNumber,
    required this.docDate,
    required this.personName,
    required this.nationalId,
    required this.bankName,
    required this.accountNumber,
    required this.shebaNumber,
    required this.description,
    required this.items,
    required this.signatures,
  });

  final Map<String, String> config;
  final Map<String, Uint8List> fontBytes;
  final String fiscalYear;
  final String docNumber;
  final String docDate;
  final String personName;
  final String nationalId;
  final String bankName;
  final String accountNumber;
  final String shebaNumber;
  final String description;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> signatures;
}

String _s(Object? value) => value?.toString() ?? '';

class _AccountingPdfBuilder {
  _AccountingPdfBuilder(this.r)
    : config = r.config,
      t = PersianPdfText.fromConfig(r.config),
      fonts = {
        for (final entry in r.fontBytes.entries)
          entry.key: ShapedFont.fromBytes(entry.value, name: entry.key),
      },
      pageFormat = DocumentPdfService.pageFormatForKey(
        r.config['pdf.paper_size'],
      ) {
    margin = pageFormat.width < PdfPageFormat.a4.width ? 22.0 : 30.0;
    final base = font('cover.value');
    theme = pw.ThemeData.withFont(base: base.pdfFont, bold: base.pdfFont);
  }

  final _AccountingPdfRequest r;
  final Map<String, String> config;
  final PersianPdfText t;
  final Map<String, ShapedFont> fonts;
  final PdfPageFormat pageFormat;
  final intl.NumberFormat numberFormat = intl.NumberFormat('#,###');
  late final double margin;
  late final pw.ThemeData theme;

  // ---------------------------------------------------------------------------
  // کمکی‌ها
  // ---------------------------------------------------------------------------

  ShapedFont font(String style) {
    final key = config['pdf.$style.font'] ?? DocumentPdfService.defaultFontKey;
    return fonts[key] ??
        (throw StateError('فونت PDF «$key» بارگذاری نشده است.'));
  }

  double size(String style, double fallback) =>
      double.tryParse(config['pdf.$style.size'] ?? '') ?? fallback;

  String cfg(String key) => config['pdf.$key'] ?? '';

  /// متنی که متن/فونت/اندازه‌اش همه از تنظیمات یک «استایل» می‌آید.
  pw.Widget configured(
    String style,
    double fallbackSize, {
    pw.TextAlign align = pw.TextAlign.right,
  }) {
    return t.text(
      cfg(style),
      font(style),
      fontSize: size(style, fallbackSize),
      textAlign: align,
    );
  }

  pw.Widget line(
    List<(String, String)> pairs,
    String labelStyle,
    String valueStyle, {
    bool expandLast = false,
  }) {
    return t.labelValue(
      pairs,
      labelFont: font(labelStyle),
      valueFont: font(valueStyle),
      labelSize: size(labelStyle, 8),
      valueSize: size(valueStyle, 8),
      expandLast: expandLast,
    );
  }

  pw.Widget coverLine(List<(String, String)> pairs) =>
      line(pairs, 'cover.label', 'cover.value');

  pw.Widget estimateLine(
    List<(String, String)> pairs, {
    bool expandLast = false,
  }) => line(pairs, 'estimate.label', 'estimate.value', expandLast: expandLast);

  // ---------------------------------------------------------------------------
  // ساخت سند
  // ---------------------------------------------------------------------------

  Future<Uint8List> build() async {
    try {
      final totalAmount = r.items.fold<double>(
        0,
        (sum, item) => sum + ((item['amount'] as num?) ?? 0).toDouble(),
      );
      final pdf = pw.Document();
      pdf.addPage(_coverPage(totalAmount));
      pdf.addPage(_estimatePage(totalAmount, _groupWorkItems(r.items)));
      return await pdf.save();
    } finally {
      for (final font in fonts.values) {
        font.dispose();
      }
    }
  }

  pw.Page _coverPage(double totalAmount) {
    final signatures = r.signatures
        .where((signature) => signature['page_key'] == 'cover')
        .toList();
    return pw.Page(
      pageFormat: pageFormat,
      margin: pw.EdgeInsets.all(margin),
      theme: theme,
      textDirection: pw.TextDirection.rtl,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          configured('cover.document_heading', 12, align: pw.TextAlign.center),
          pw.SizedBox(height: 8),
          configured('cover.addressee', 10),
          pw.SizedBox(height: 8),
          configured('cover.greeting', 9),
          pw.SizedBox(height: 4),
          t.text(
            cfg('cover.letter'),
            font('cover.value'),
            fontSize: size('cover.value', 8),
          ),
          pw.SizedBox(height: 8),
          _metadataTable(numberFormat.format(totalAmount)),
          pw.SizedBox(height: 8),
          _budgetItemsTable(),
          pw.SizedBox(height: 8),
          _personDetails(),
          pw.SizedBox(height: 4),
          _descriptionBox(),
          pw.Spacer(),
          _signatureGrid(
            'cover.value',
            signatures,
            caption: cfg('cover.signature_caption'),
            showBorder: cfg('cover.signature_table') == 'true',
          ),
        ],
      ),
    );
  }

  pw.Page _estimatePage(
    double totalAmount,
    List<Map<String, dynamic>> workGroups,
  ) {
    final signatures = r.signatures
        .where((signature) => signature['page_key'] == 'estimate')
        .take(2)
        .toList();
    Map<String, dynamic>? signatureAt(int index) =>
        index < signatures.length ? signatures[index] : null;

    return pw.Page(
      pageFormat: pageFormat,
      margin: pw.EdgeInsets.all(margin),
      theme: theme,
      textDirection: pw.TextDirection.rtl,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          configured(
            'estimate.document_heading',
            12,
            align: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 8),
          configured('estimate.heading', 15, align: pw.TextAlign.center),
          pw.SizedBox(height: 5),
          estimateLine([
            (cfg('estimate.document_number_label'), r.docNumber),
            (cfg('estimate.document_date_label'), r.docDate),
            (cfg('estimate.person_label'), r.personName),
          ]),
          pw.SizedBox(height: 5),
          _estimateLetter(
            letter: cfg('estimate.unit_letter'),
            addresseeStyle: 'estimate.addressee',
            greetingStyle: 'estimate.greeting',
            signature: signatureAt(0),
          ),
          pw.SizedBox(height: 5),
          _estimateLetter(
            letter: cfg('estimate.deputy_letter'),
            addresseeStyle: 'estimate.deputy_addressee',
            greetingStyle: 'estimate.deputy_greeting',
            signature: signatureAt(1),
          ),
          pw.SizedBox(height: 18),
          estimateLine([
            (
              cfg('estimate.description_label'),
              r.description.isEmpty
                  ? cfg('estimate.empty_description')
                  : r.description,
            ),
          ], expandLast: true),
          pw.SizedBox(height: 8),
          _estimateTable(workGroups),
          pw.SizedBox(height: 8),
          pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(7),
              decoration: pw.BoxDecoration(border: pw.Border.all()),
              child: estimateLine([
                (
                  cfg('estimate.payment_total_label'),
                  '${numberFormat.format(totalAmount)} ریال',
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // بخش‌های صفحهٔ اول
  // ---------------------------------------------------------------------------

  pw.Widget _metadataTable(String amount) {
    // ستون ۰ (چپ، پهن) و ستون ۱ (راست، باریک)؛ پس جفت‌ها معکوس چیده می‌شوند.
    pw.TableRow row(List<(String, String)> pairs) => pw.TableRow(
      children: [
        for (final pair in pairs.reversed)
          pw.Padding(
            padding: const pw.EdgeInsets.all(6),
            child: coverLine([pair]),
          ),
      ],
    );
    return pw.Table(
      border: pw.TableBorder.all(width: 0.7),
      columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(1)},
      children: [
        row([
          (cfg('cover.fiscal_year_label'), r.fiscalYear),
          (cfg('cover.document_number_label'), r.docNumber),
        ]),
        row([
          (cfg('cover.amount_label'), amount),
          (cfg('cover.document_date_label'), r.docDate),
        ]),
      ],
    );
  }

  pw.Widget _budgetItemsTable() {
    final rows = <List<String>>[
      for (var index = 0; index < r.items.length; index++)
        _coverRow(index, r.items[index]),
    ];
    return t.table(
      headers: [
        cfg('cover.budget.row'),
        cfg('cover.budget.design.code'),
        cfg('cover.budget.design.title'),
        cfg('cover.budget.project'),
        cfg('cover.budget.fasl_resource'),
        cfg('cover.budget.payment_type'),
        cfg('cover.budget.amount'),
      ],
      rows: rows,
      // ترتیب منطقی: ردیف، کد و عنوان طرح، پروژه، فصل/منبع، نوع پرداخت، مبلغ
      columnWidths: const [
        pw.FlexColumnWidth(0.5),
        pw.FlexColumnWidth(1),
        pw.FlexColumnWidth(1.8),
        pw.FlexColumnWidth(1.3),
        pw.FlexColumnWidth(1.3),
        pw.FlexColumnWidth(0.8),
        pw.FlexColumnWidth(1.1),
      ],
      headerFont: font('cover.table.header'),
      headerSize: size('cover.table.header', 7),
      bodyFont: font('cover.table.body'),
      bodySize: size('cover.table.body', 7),
      borderWidth: 0.5,
      cellPadding: const pw.EdgeInsets.all(3),
    );
  }

  List<String> _coverRow(int index, Map<String, dynamic> item) {
    String joined(List<Object?> parts, String separator) =>
        parts.map(_s).where((part) => part.isNotEmpty).join(separator);
    return [
      '${index + 1}',
      _s(item['design_code']),
      _s(item['design_title']),
      _s(item['project_title']),
      joined([item['fasl_title'], item['resource_title']], ' / '),
      _s(item['payment_type_title']),
      numberFormat.format(item['amount'] ?? 0),
    ];
  }

  pw.Widget _personDetails() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.7)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          t.text(
            cfg('cover.person_heading'),
            font('cover.value'),
            fontSize: size('cover.value', 8),
          ),
          pw.SizedBox(height: 7),
          coverLine([
            (cfg('cover.person_name_label'), r.personName),
            (cfg('cover.national_id_label'), r.nationalId),
          ]),
          pw.SizedBox(height: 7),
          coverLine([
            (cfg('cover.bank_label'), r.bankName),
            (cfg('cover.account_label'), r.accountNumber),
            (cfg('cover.sheba_label'), formatShebaForDisplay(r.shebaNumber)),
          ]),
        ],
      ),
    );
  }

  pw.Widget _descriptionBox() {
    // ستون ۰ (چپ) شرح، ستون ۱ (راست) عنوان
    return pw.Table(
      border: pw.TableBorder.all(width: 0.7),
      columnWidths: const {0: pw.FlexColumnWidth(9), 1: pw.FlexColumnWidth(1)},
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: t.text(
                r.description.isEmpty ? '—' : r.description,
                font('cover.value'),
                fontSize: size('cover.value', 8),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(6),
              child: t.text(
                cfg('cover.description_heading'),
                font('cover.label'),
                fontSize: size('cover.label', 8),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // بخش‌های صفحهٔ برآورد
  // ---------------------------------------------------------------------------

  pw.Widget _estimateTable(List<Map<String, dynamic>> workItems) {
    final rows = <List<String>>[
      for (var index = 0; index < workItems.length; index++)
        [
          '${index + 1}',
          _s(workItems[index]['title']),
          numberFormat.format(workItems[index]['total_amount'] ?? 0),
          numberFormat.format(workItems[index]['paid_before'] ?? 0),
          numberFormat.format(workItems[index]['current_payment'] ?? 0),
          numberFormat.format(workItems[index]['remaining'] ?? 0),
        ],
    ];
    return t.table(
      headers: [
        cfg('estimate.budget.row'),
        cfg('estimate.budget.work'),
        cfg('estimate.budget.total'),
        cfg('estimate.budget.previous_payment'),
        cfg('estimate.budget.current_payment'),
        cfg('estimate.budget.remaining'),
      ],
      rows: rows,
      // ترتیب منطقی: ردیف، خدمات، کل، قبلی، این پرداخت، مانده
      columnWidths: const [
        pw.FlexColumnWidth(0.9),
        pw.FlexColumnWidth(1.5),
        pw.FlexColumnWidth(1.3),
        pw.FlexColumnWidth(1.3),
        pw.FlexColumnWidth(1.3),
        pw.FlexColumnWidth(1.1),
      ],
      headerFont: font('estimate.table.header'),
      headerSize: size('estimate.table.header', 8),
      bodyFont: font('estimate.table.body'),
      bodySize: size('estimate.table.body', 8),
      borderWidth: 0.6,
      cellPadding: const pw.EdgeInsets.all(4),
      headerPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 8),
    );
  }

  pw.Widget _estimateLetter({
    required String letter,
    required String addresseeStyle,
    required String greetingStyle,
    required Map<String, dynamic>? signature,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          configured(addresseeStyle, 10),
          pw.SizedBox(height: 8),
          configured(greetingStyle, 9),
          pw.SizedBox(height: 8),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Expanded(
                  child: t.text(
                    letter,
                    font('estimate.value'),
                    fontSize: size('estimate.value', 8),
                  ),
                ),
                pw.SizedBox(width: 10),
                pw.SizedBox(
                  width: 145,
                  child: _signatureCell(
                    'estimate.value',
                    signature == null ? '' : _s(signature['role_title']),
                    _s(signature?['signer_name']),
                    cfg('estimate.signature_caption'),
                    height: 42,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // امضاها
  // ---------------------------------------------------------------------------

  pw.Widget _signatureGrid(
    String style,
    List<Map<String, dynamic>> signatures, {
    required String caption,
    required bool showBorder,
  }) {
    if (signatures.isEmpty) return pw.SizedBox(height: 56);
    final cells = <pw.Widget>[
      for (final signature in signatures)
        _signatureCell(
          style,
          _s(signature['role_title']),
          _s(signature['signer_name']),
          caption,
          height: 56,
        ),
    ];
    final rows = <pw.Widget>[];
    for (var index = 0; index < cells.length; index += 3) {
      final rowCells = cells.skip(index).take(3).toList();
      // ردیف ناقص را از انتها پر می‌کنیم تا امضای اول همیشه سمت راست بماند
      while (rowCells.length < 3) {
        rowCells.add(pw.SizedBox());
      }
      rows.add(
        pw.Table(
          columnWidths: const {
            0: pw.FlexColumnWidth(1),
            1: pw.FlexColumnWidth(1),
            2: pw.FlexColumnWidth(1),
          },
          border: showBorder
              ? pw.TableBorder.all(width: 0.5)
              : pw.TableBorder.symmetric(),
          children: [pw.TableRow(children: rowCells.reversed.toList())],
        ),
      );
      if (index + 3 < cells.length) rows.add(pw.SizedBox(height: 8));
    }
    return pw.Column(children: rows);
  }

  pw.Widget _signatureCell(
    String style,
    String title,
    String signer,
    String caption, {
    double height = 48,
  }) {
    final cellFont = font(style);
    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 7),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          t.text(title, cellFont, fontSize: 7, textAlign: pw.TextAlign.center),
          pw.SizedBox(height: 2),
          t.text(
            signer.isEmpty ? caption : signer,
            cellFont,
            fontSize: 7,
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // گروه‌بندی اقلام کار
  // ---------------------------------------------------------------------------

  List<Map<String, dynamic>> _groupWorkItems(List<Map<String, dynamic>> items) {
    final groups = <String, Map<String, dynamic>>{};
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final workItemId = item['work_item_id'];
      final key = workItemId == null ? 'legacy-$index' : 'work-$workItemId';
      final group = groups.putIfAbsent(
        key,
        () => {
          'title':
              item['work_item_title'] ?? item['description'] ?? 'خدمات/خرید',
          'description': item['work_description'] ?? item['description'] ?? '',
          'total_amount': item['work_total_amount'] ?? item['amount'],
          'paid_before': item['work_paid_before_amount'] ?? 0,
          'current_payment': 0.0,
        },
      );
      group['current_payment'] =
          (group['current_payment'] as double) +
          ((item['amount'] as num?) ?? 0).toDouble();
    }

    for (final group in groups.values) {
      final paidBefore = ((group['paid_before'] as num?) ?? 0).toDouble();
      final currentPayment = group['current_payment'] as double;
      group['remaining'] = math.max(
        0,
        ((group['total_amount'] as num?) ?? 0).toDouble() -
            paidBefore -
            currentPayment,
      );
    }
    return groups.values.toList();
  }
}
