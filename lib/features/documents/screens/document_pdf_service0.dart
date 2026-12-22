// import 'dart:math' as math;

// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart' as intl;
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import 'package:tankhah/core/database/database_service.dart';
// import 'package:tankhah/core/utils/currency_formatter.dart';
// import 'package:tankhah/core/utils/persian_pdf_text.dart';
// import 'package:tankhah/core/utils/pdf_export.dart';
// import 'package:tankhah/core/utils/pdf_font_catalog.dart';

// class DocumentPaperSize {
//   final String key;
//   final String label;
//   final PdfPageFormat format;

//   const DocumentPaperSize(this.key, this.label, this.format);
// }

// class DocumentPdfService {
//   static final _fontCache = <String, Future<pw.Font>>{};

//   static const paperSizes = [
//     DocumentPaperSize('a4', 'A4 (پیش‌فرض)', PdfPageFormat.a4),
//     DocumentPaperSize('a3', 'A3', PdfPageFormat.a3),
//     DocumentPaperSize('a5', 'A5', PdfPageFormat.a5),
//     DocumentPaperSize('letter', 'Letter', PdfPageFormat.letter),
//     DocumentPaperSize('legal', 'Legal', PdfPageFormat.legal),
//   ];

//   static PdfPageFormat pageFormatForKey(String? key) {
//     return paperSizes.where((size) => size.key == key).firstOrNull?.format ??
//         PdfPageFormat.a4;
//   }

//   static String documentPdfFileName(String docDate, String docNumber) {
//     final dateParts = normalizeDigits(docDate).split('/');
//     if (dateParts.length != 3 ||
//         dateParts.any((part) => int.tryParse(part) == null)) {
//       throw FormatException('تاریخ سند برای نام فایل PDF معتبر نیست.', docDate);
//     }
//     final date = [
//       dateParts[0],
//       dateParts[1].padLeft(2, '0'),
//       dateParts[2].padLeft(2, '0'),
//     ].join();
//     final number = normalizeDigits(docNumber.trim()).padLeft(3, '0');
//     return '$date-$number.pdf';
//   }

//   static Future<void> printAccountingDocument({
//     required String fiscalYear,
//     required String docNumber,
//     required String docDate,
//     required String personName,
//     required String nationalId,
//     required String bankName,
//     required String accountNumber,
//     required String shebaNumber,
//     required String description,
//     required List<Map<String, dynamic>> items,
//     required List<Map<String, dynamic>> signatures,
//     required Map<String, String> settings,
//   }) async {
//     final pdfBytes = await buildAccountingDocument(
//       fiscalYear: fiscalYear,
//       docNumber: docNumber,
//       docDate: docDate,
//       personName: personName,
//       nationalId: nationalId,
//       bankName: bankName,
//       accountNumber: accountNumber,
//       shebaNumber: shebaNumber,
//       description: description,
//       items: items,
//       signatures: signatures,
//       settings: settings,
//     );
//     final config = {...DatabaseService.defaultAppSettings, ...settings};
//     final export = await savePdfExport(
//       bytes: pdfBytes,
//       fileName: documentPdfFileName(docDate, docNumber),
//     );
//     await Printing.layoutPdf(
//       name: documentPdfFileName(docDate, docNumber),
//       format: pageFormatForKey(config['pdf.paper_size']),
//       onLayout: (_) async => pdfBytes,
//     );
//     await openPdfExport(
//       export,
//       openFolder: config['pdf.open_folder_after_export'] == 'true',
//       openFile: config['pdf.open_file_after_export'] == 'true',
//     );
//     if (config['pdf.share_file'] == 'true') {
//       await sharePdfExport(export);
//     }
//   }

//   static Future<Uint8List> buildAccountingDocument({
//     required String fiscalYear,
//     required String docNumber,
//     required String docDate,
//     required String personName,
//     required String nationalId,
//     required String bankName,
//     required String accountNumber,
//     required String shebaNumber,
//     required String description,
//     required List<Map<String, dynamic>> items,
//     required List<Map<String, dynamic>> signatures,
//     required Map<String, String> settings,
//   }) async {
//     final config = {...DatabaseService.defaultAppSettings, ...settings};
//     final pageFormat = pageFormatForKey(config['pdf.paper_size']);
//     final fontKeys = config.keys
//         .where((key) => key.startsWith('pdf.') && key.endsWith('.font'))
//         .map((key) => config[key]!)
//         .toSet()
//         .toList();
//     final fonts = <String, pw.Font>{};
//     for (final key in fontKeys) {
//       fonts[key] = await _loadFont(key);
//     }
//     fonts.putIfAbsent(
//       'vazirmatn',
//       () => throw StateError('فونت پیش‌فرض PDF در تنظیمات تعریف نشده است.'),
//     );
//     pw.Font fontFor(String style) =>
//         fonts[config['pdf.$style.font'] ?? 'vazirmatn']!;
//     double sizeFor(String style, double fallback) =>
//         double.tryParse(config['pdf.$style.size'] ?? '') ?? fallback;
//     final coverLabelFont = fontFor('cover.label');
//     final coverValueFont = fontFor('cover.value');
//     final estimateLabelFont = fontFor('estimate.label');
//     final estimateValueFont = fontFor('estimate.value');
//     final pdf = pw.Document();
//     final numberFormat = intl.NumberFormat('#,###');
//     final totalAmount = items.fold<double>(
//       0,
//       (sum, item) => sum + (item['amount'] as num).toDouble(),
//     );
//     final workGroups = _groupWorkItems(items);
//     final coverSignatures = signatures
//         .where((signature) => signature['page_key'] == 'cover')
//         .toList();
//     final estimateSignatures = signatures
//         .where((signature) => signature['page_key'] == 'estimate')
//         .take(2)
//         .toList();
//     final pageMargin = pageFormat.width < PdfPageFormat.a4.width ? 22.0 : 30.0;
//     final font = fontFor('cover.value');
//     final theme = pw.ThemeData.withFont(base: font, bold: font);

//     pdf.addPage(
//       pw.Page(
//         pageFormat: pageFormat,
//         margin: pw.EdgeInsets.all(pageMargin),
//         theme: theme,
//         textDirection: pw.TextDirection.rtl,
//         build: (_) => pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.stretch,
//           children: [
//             _pdfText(
//               config['pdf.cover.document_heading']!,
//               fontFor('cover.document_heading'),
//               fontSize: sizeFor('cover.document_heading', 12),
//               textAlign: pw.TextAlign.center,
//             ),
//             pw.SizedBox(height: 8),
//             _pdfText(
//               config['pdf.cover.addressee']!,
//               fontFor('cover.addressee'),
//               fontSize: sizeFor('cover.addressee', 10),
//             ),
//             _pdfText(
//               config['pdf.cover.greeting']!,
//               fontFor('cover.greeting'),
//               fontSize: sizeFor('cover.greeting', 9),
//             ),
//             pw.SizedBox(height: 4),
//             _pdfText(
//               config['pdf.cover.letter']!,
//               coverValueFont,
//               fontSize: sizeFor('cover.value', 8),
//             ),
//             pw.SizedBox(height: 8),
//             _metadataTable(
//               labelFont: coverLabelFont,
//               valueFont: coverValueFont,
//               labelSize: sizeFor('cover.label', 8),
//               valueSize: sizeFor('cover.value', 8),
//               config: config,
//               fiscalYear: fiscalYear,
//               docNumber: docNumber,
//               docDate: docDate,
//               amount: numberFormat.format(totalAmount),
//             ),
//             pw.SizedBox(height: 8),
//             _budgetItemsTable(
//               items,
//               numberFormat,
//               config,
//               headerFont: fontFor('cover.table.header'),
//               headerSize: sizeFor('cover.table.header', 7),
//               bodyFont: fontFor('cover.table.body'),
//               bodySize: sizeFor('cover.table.body', 7),
//             ),
//             pw.SizedBox(height: 8),
//             _personDetails(
//               labelFont: coverLabelFont,
//               valueFont: coverValueFont,
//               labelSize: sizeFor('cover.label', 8),
//               valueSize: sizeFor('cover.value', 8),
//               config: config,
//               personName: personName,
//               nationalId: nationalId,
//               bankName: bankName,
//               accountNumber: accountNumber,
//               shebaNumber: formatShebaForDisplay(shebaNumber),
//             ),
//             pw.SizedBox(height: 4),
//             _descriptionBox(
//               description,
//               config,
//               labelFont: coverLabelFont,
//               valueFont: coverValueFont,
//               labelSize: sizeFor('cover.label', 8),
//               valueSize: sizeFor('cover.value', 8),
//             ),
//             pw.Spacer(),
//             _signatureGrid(
//               font,
//               coverSignatures,
//               caption: config['pdf.cover.signature_caption']!,
//               showBorder: config['pdf.cover.signature_table'] == 'true',
//             ),
//           ],
//         ),
//       ),
//     );

//     pdf.addPage(
//       pw.Page(
//         pageFormat: pageFormat,
//         margin: pw.EdgeInsets.all(pageMargin),
//         theme: theme,
//         textDirection: pw.TextDirection.rtl,
//         build: (_) => pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.stretch,
//           children: [
//             _pdfText(
//               config['pdf.estimate.document_heading']!,
//               fontFor('estimate.document_heading'),
//               fontSize: sizeFor('estimate.document_heading', 12),
//               textAlign: pw.TextAlign.center,
//             ),
//             pw.SizedBox(height: 8),
//             _pdfText(
//               config['pdf.estimate.heading']!,
//               fontFor('estimate.heading'),
//               fontSize: sizeFor('estimate.heading', 15),
//               textAlign: pw.TextAlign.center,
//             ),
//             pw.SizedBox(height: 5),
//             _labelValueLine(
//               [
//                 (config['pdf.estimate.document_number_label']!, docNumber),
//                 (config['pdf.estimate.document_date_label']!, docDate),
//                 (config['pdf.estimate.person_label']!, personName),
//               ],
//               labelFont: estimateLabelFont,
//               valueFont: estimateValueFont,
//               labelSize: sizeFor('estimate.label', 8),
//               valueSize: sizeFor('estimate.value', 8),
//             ),
//             pw.SizedBox(height: 5),
//             _estimateLetter(
//               config['pdf.estimate.unit_letter']!,
//               config['pdf.estimate.addressee']!,
//               config['pdf.estimate.greeting']!,
//               estimateSignatures.isEmpty ? null : estimateSignatures[0],
//               config['pdf.estimate.signature_caption']!,
//               fontFor('estimate.value'),
//               fontFor('estimate.addressee'),
//               fontFor('estimate.greeting'),
//               addresseeSize: sizeFor('estimate.addressee', 10),
//               greetingSize: sizeFor('estimate.greeting', 9),
//             ),
//             pw.SizedBox(height: 5),
//             _estimateLetter(
//               config['pdf.estimate.deputy_letter']!,
//               config['pdf.estimate.deputy_addressee']!,
//               config['pdf.estimate.deputy_greeting']!,
//               estimateSignatures.length < 2 ? null : estimateSignatures[1],
//               config['pdf.estimate.signature_caption']!,
//               fontFor('estimate.value'),
//               fontFor('estimate.deputy_addressee'),
//               fontFor('estimate.deputy_greeting'),
//               addresseeSize: sizeFor('estimate.deputy_addressee', 10),
//               greetingSize: sizeFor('estimate.deputy_greeting', 9),
//             ),
//             pw.SizedBox(height: 18),
//             _labelValueLine(
//               [
//                 (
//                   config['pdf.estimate.description_label']!,
//                   description.isEmpty
//                       ? config['pdf.estimate.empty_description']!
//                       : description,
//                 ),
//               ],
//               labelFont: estimateLabelFont,
//               valueFont: estimateValueFont,
//               labelSize: sizeFor('estimate.label', 8),
//               valueSize: sizeFor('estimate.value', 8),
//             ),
//             pw.SizedBox(height: 8),
//             _estimateTable(
//               workGroups,
//               numberFormat,
//               config,
//               headerFont: fontFor('estimate.table.header'),
//               headerSize: sizeFor('estimate.table.header', 8),
//               bodyFont: fontFor('estimate.table.body'),
//               bodySize: sizeFor('estimate.table.body', 8),
//             ),
//             pw.SizedBox(height: 8),
//             pw.Align(
//               alignment: pw.Alignment.centerLeft,
//               child: pw.Container(
//                 padding: const pw.EdgeInsets.all(7),
//                 decoration: pw.BoxDecoration(border: pw.Border.all()),
//                 child: _labelValueLine(
//                   [
//                     (
//                       config['pdf.estimate.payment_total_label']!,
//                       '${numberFormat.format(totalAmount)} ریال',
//                     ),
//                   ],
//                   labelFont: estimateLabelFont,
//                   valueFont: estimateValueFont,
//                   labelSize: sizeFor('estimate.label', 8),
//                   valueSize: sizeFor('estimate.value', 8),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );

//     return pdf.save();
//   }

//   static Future<pw.Font> _loadFont(String key) {
//     final asset = documentPdfFontAssets[key];
//     if (asset == null) {
//       throw ArgumentError.value(key, 'font', 'فونت PDF در برنامه موجود نیست.');
//     }
//     return _fontCache.putIfAbsent(
//       key,
//       () async => pw.Font.ttf(await rootBundle.load(asset)),
//     );
//   }

//   static pw.RichText _pdfText(
//     String value,
//     pw.Font font, {
//     double fontSize = 9,
//     pw.TextAlign textAlign = pw.TextAlign.right,
//   }) {
//     return persianPdfText(
//       value,
//       font,
//       fontSize: fontSize,
//       textAlign: textAlign,
//     );
//   }

//   static pw.RichText _labelValueLine(
//     List<(String, String)> pairs, {
//     required pw.Font labelFont,
//     required pw.Font valueFont,
//     required double labelSize,
//     required double valueSize,
//   }) {
//     final spans = <pw.InlineSpan>[];
//     for (var index = pairs.length - 1; index >= 0; index--) {
//       if (index < pairs.length - 1) {
//         spans.add(const pw.TextSpan(text: '    '));
//       }
//       spans
//         ..addAll(
//           _textSpans(
//             pairs[index].$2,
//             pw.TextStyle(font: valueFont, fontSize: valueSize),
//           ),
//         )
//         ..addAll(
//           _textSpans(
//             '${pairs[index].$1}: ',
//             pw.TextStyle(font: labelFont, fontSize: labelSize),
//           ),
//         );
//     }
//     return pw.RichText(
//       text: pw.TextSpan(children: spans),
//       textDirection: pw.TextDirection.ltr,
//     );
//   }

//   static List<pw.TextSpan> _textSpans(String value, pw.TextStyle style) =>
//       persianPdfTextSpans(value, style);

//   static List<Map<String, dynamic>> _groupWorkItems(
//     List<Map<String, dynamic>> items,
//   ) {
//     final groups = <String, Map<String, dynamic>>{};
//     for (var index = 0; index < items.length; index++) {
//       final item = items[index];
//       final workItemId = item['work_item_id'];
//       final key = workItemId == null ? 'legacy-$index' : 'work-$workItemId';
//       final group = groups.putIfAbsent(
//         key,
//         () => {
//           'title':
//               item['work_item_title'] ?? item['description'] ?? 'خدمات/خرید',
//           'description': item['work_description'] ?? item['description'] ?? '',
//           'total_amount': item['work_total_amount'] ?? item['amount'],
//           'paid_before': item['work_paid_before_amount'] ?? 0,
//           'current_payment': 0.0,
//         },
//       );
//       group['current_payment'] =
//           (group['current_payment'] as double) +
//           (item['amount'] as num).toDouble();
//     }

//     for (final group in groups.values) {
//       final paidBefore = (group['paid_before'] as num).toDouble();
//       final currentPayment = group['current_payment'] as double;
//       group['remaining'] = math.max(
//         0,
//         (group['total_amount'] as num).toDouble() - paidBefore - currentPayment,
//       );
//     }
//     return groups.values.toList();
//   }

//   static pw.Widget _metadataTable({
//     required pw.Font labelFont,
//     required pw.Font valueFont,
//     required double labelSize,
//     required double valueSize,
//     required Map<String, String> config,
//     required String fiscalYear,
//     required String docNumber,
//     required String docDate,
//     required String amount,
//   }) {
//     return pw.Table(
//       border: pw.TableBorder.all(width: 0.7),
//       columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(1)},
//       children: [
//         _labelTableRow(
//           [
//             (config['pdf.cover.fiscal_year_label']!, fiscalYear),
//             (config['pdf.cover.document_number_label']!, docNumber),
//           ],
//           labelFont: labelFont,
//           valueFont: valueFont,
//           labelSize: labelSize,
//           valueSize: valueSize,
//         ),
//         _labelTableRow(
//           [
//             (config['pdf.cover.amount_label']!, amount),
//             (config['pdf.cover.document_date_label']!, docDate),
//           ],
//           labelFont: labelFont,
//           valueFont: valueFont,
//           labelSize: labelSize,
//           valueSize: valueSize,
//         ),
//       ],
//     );
//   }

//   static pw.TableRow _labelTableRow(
//     List<(String, String)> pairs, {
//     required pw.Font labelFont,
//     required pw.Font valueFont,
//     required double labelSize,
//     required double valueSize,
//   }) {
//     return pw.TableRow(
//       children: pairs.reversed
//           .map(
//             (pair) => pw.Padding(
//               padding: const pw.EdgeInsets.all(6),
//               child: _labelValueLine(
//                 [pair],
//                 labelFont: labelFont,
//                 valueFont: valueFont,
//                 labelSize: labelSize,
//                 valueSize: valueSize,
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }

//   static pw.Widget _budgetItemsTable(
//     List<Map<String, dynamic>> items,
//     intl.NumberFormat numberFormat,
//     Map<String, String> config, {
//     required pw.Font headerFont,
//     required double headerSize,
//     required pw.Font bodyFont,
//     required double bodySize,
//   }) {
//     final headers = [
//       config['pdf.cover.budget.row']!,
//       config['pdf.cover.budget.design']!,
//       config['pdf.cover.budget.project']!,
//       config['pdf.cover.budget.fasl_resource']!,
//       config['pdf.cover.budget.payment_type']!,
//       config['pdf.cover.budget.amount']!,
//     ];
//     final rows = List.generate(items.length, (index) {
//       final item = items[index];
//       final designCode = item['design_code']?.toString() ?? '';
//       final designTitle = item['design_title']?.toString() ?? '';
//       final design = [
//         if (designCode.isNotEmpty) designCode,
//         if (designTitle.isNotEmpty) designTitle,
//       ].join(' - ');
//       return [
//         '${index + 1}',
//         design,
//         item['project_title'] ?? '',
//         '${item['fasl_title'] ?? ''} / ${item['resource_title'] ?? ''}',
//         item['payment_type_title'] ?? '',
//         numberFormat.format(item['amount']),
//       ];
//     });
//     return pw.TableHelper.fromTextArray(
//       headers: headers.reversed
//           .map(
//             (text) => _pdfText(
//               text,
//               headerFont,
//               fontSize: headerSize,
//               textAlign: pw.TextAlign.center,
//             ),
//           )
//           .toList(),
//       data: rows
//           .map(
//             (row) => row.reversed
//                 .map(
//                   (text) => _pdfText(
//                     text.toString(),
//                     bodyFont,
//                     fontSize: bodySize,
//                     textAlign: pw.TextAlign.center,
//                   ),
//                 )
//                 .toList(),
//           )
//           .toList(),
//       headerDirection: pw.TextDirection.rtl,
//       tableDirection: pw.TextDirection.rtl,
//       headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
//       border: pw.TableBorder.all(width: 0.5),
//       cellAlignment: pw.Alignment.center,
//       headerAlignment: pw.Alignment.center,
//       columnWidths: const {
//         0: pw.FlexColumnWidth(1.1),
//         1: pw.FlexColumnWidth(1.3),
//         2: pw.FlexColumnWidth(1.6),
//         3: pw.FlexColumnWidth(1.5),
//         4: pw.FlexColumnWidth(1.6),
//         5: pw.FlexColumnWidth(0.9),
//       },
//       headerHeight: 24,
//       cellStyle: pw.TextStyle(font: bodyFont, fontSize: bodySize),
//       headerStyle: pw.TextStyle(font: headerFont, fontSize: headerSize),
//       cellPadding: const pw.EdgeInsets.all(3),
//       headerPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 6),
//     );
//   }

//   static pw.Widget _personDetails({
//     required pw.Font labelFont,
//     required pw.Font valueFont,
//     required double labelSize,
//     required double valueSize,
//     required Map<String, String> config,
//     required String personName,
//     required String nationalId,
//     required String bankName,
//     required String accountNumber,
//     required String shebaNumber,
//   }) {
//     return pw.Container(
//       padding: const pw.EdgeInsets.all(6),
//       decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.7)),
//       child: pw.Column(
//         crossAxisAlignment: pw.CrossAxisAlignment.stretch,
//         children: [
//           _pdfText(
//             config['pdf.cover.person_heading']!,
//             valueFont,
//             fontSize: valueSize,
//           ),
//           pw.SizedBox(height: 7),
//           _labelValueLine(
//             [
//               (config['pdf.cover.person_name_label']!, personName),
//               (config['pdf.cover.national_id_label']!, nationalId),
//             ],
//             labelFont: labelFont,
//             valueFont: valueFont,
//             labelSize: labelSize,
//             valueSize: valueSize,
//           ),
//           pw.SizedBox(height: 7),
//           _labelValueLine(
//             [
//               (config['pdf.cover.bank_label']!, bankName),
//               (config['pdf.cover.account_label']!, accountNumber),
//               (config['pdf.cover.sheba_label']!, shebaNumber),
//             ],
//             labelFont: labelFont,
//             valueFont: valueFont,
//             labelSize: labelSize,
//             valueSize: valueSize,
//           ),
//         ],
//       ),
//     );
//   }

//   static pw.Widget _descriptionBox(
//     String description,
//     Map<String, String> config, {
//     required pw.Font labelFont,
//     required pw.Font valueFont,
//     required double labelSize,
//     required double valueSize,
//   }) {
//     return pw.Table(
//       border: pw.TableBorder.all(width: 0.7),
//       columnWidths: const {0: pw.FlexColumnWidth(9), 1: pw.FlexColumnWidth(1)},
//       children: [
//         pw.TableRow(
//           children: [
//             pw.Padding(
//               padding: const pw.EdgeInsets.all(6),
//               child: _pdfText(
//                 description.isEmpty ? '—' : description,
//                 valueFont,
//                 fontSize: valueSize,
//               ),
//             ),
//             pw.Padding(
//               padding: const pw.EdgeInsets.all(6),
//               child: _pdfText(
//                 config['pdf.cover.description_heading']!,
//                 labelFont,
//                 fontSize: labelSize,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   static pw.Widget _estimateTable(
//     List<Map<String, dynamic>> workItems,
//     intl.NumberFormat numberFormat,
//     Map<String, String> config, {
//     required pw.Font headerFont,
//     required double headerSize,
//     required pw.Font bodyFont,
//     required double bodySize,
//   }) {
//     final headers = [
//       config['pdf.estimate.budget.row']!,
//       config['pdf.estimate.budget.work']!,
//       config['pdf.estimate.budget.total']!,
//       config['pdf.estimate.budget.previous_payment']!,
//       config['pdf.estimate.budget.current_payment']!,
//       config['pdf.estimate.budget.remaining']!,
//     ];
//     final rows = List.generate(workItems.length, (index) {
//       final item = workItems[index];
//       final title = item['title'].toString();
//       return [
//         '${index + 1}',
//         title,
//         numberFormat.format(item['total_amount']),
//         numberFormat.format(item['paid_before']),
//         numberFormat.format(item['current_payment']),
//         numberFormat.format(item['remaining']),
//       ];
//     });
//     return pw.TableHelper.fromTextArray(
//       headers: headers.reversed
//           .map(
//             (text) => _pdfText(
//               text,
//               headerFont,
//               fontSize: headerSize,
//               textAlign: pw.TextAlign.center,
//             ),
//           )
//           .toList(),
//       data: rows
//           .map(
//             (row) => row.reversed
//                 .map(
//                   (text) => _pdfText(
//                     text.toString(),
//                     bodyFont,
//                     fontSize: bodySize,
//                     textAlign: pw.TextAlign.center,
//                   ),
//                 )
//                 .toList(),
//           )
//           .toList(),
//       headerDirection: pw.TextDirection.rtl,
//       tableDirection: pw.TextDirection.rtl,
//       headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
//       border: pw.TableBorder.all(width: 0.6),
//       cellAlignment: pw.Alignment.center,
//       headerAlignment: pw.Alignment.center,
//       columnWidths: const {
//         0: pw.FlexColumnWidth(1.1),
//         1: pw.FlexColumnWidth(1.3),
//         2: pw.FlexColumnWidth(1.3),
//         3: pw.FlexColumnWidth(1.3),
//         4: pw.FlexColumnWidth(1.5),
//         5: pw.FlexColumnWidth(0.9),
//       },
//       headerHeight: 28,
//       cellStyle: pw.TextStyle(font: bodyFont, fontSize: bodySize),
//       headerStyle: pw.TextStyle(font: headerFont, fontSize: headerSize),
//       cellPadding: const pw.EdgeInsets.all(4),
//       headerPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 6),
//     );
//   }

//   static pw.Widget _signatureGrid(
//     pw.Font font,
//     List<Map<String, dynamic>> signatures, {
//     required String caption,
//     required bool showBorder,
//   }) {
//     final roles = signatures.map((signature) {
//       return _signatureCell(
//         font,
//         '${signature['role_number']} - ${signature['role_title']}',
//         signature['signer_name']?.toString() ?? '',
//         caption,
//         height: 56,
//       );
//     }).toList();
//     if (roles.isEmpty) return pw.SizedBox(height: 56);
//     final rows = <pw.Widget>[];
//     for (var index = 0; index < roles.length; index += 3) {
//       final rowRoles = roles.skip(index).take(3).toList().reversed.toList();
//       rows.add(
//         pw.Table(
//           columnWidths: const {
//             0: pw.FlexColumnWidth(1),
//             1: pw.FlexColumnWidth(1),
//             2: pw.FlexColumnWidth(1),
//           },
//           border: showBorder
//               ? pw.TableBorder.all(width: 0.5)
//               : pw.TableBorder.symmetric(),
//           children: [pw.TableRow(children: rowRoles)],
//         ),
//       );
//       if (index + 3 < roles.length) rows.add(pw.SizedBox(height: 8));
//     }
//     return pw.Column(children: rows);
//   }

//   static pw.Widget _estimateLetter(
//     String text,
//     String addressee,
//     String greeting,
//     Map<String, dynamic>? signature,
//     String caption,
//     pw.Font font,
//     pw.Font addresseeFont,
//     pw.Font greetingFont, {
//     required double addresseeSize,
//     required double greetingSize,
//   }) {
//     return pw.Container(
//       padding: const pw.EdgeInsets.all(6),
//       decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
//       child: pw.Column(
//         crossAxisAlignment: pw.CrossAxisAlignment.stretch,
//         children: [
//           _pdfText(addressee, addresseeFont, fontSize: addresseeSize),
//           pw.SizedBox(height: 8),
//           _pdfText(greeting, greetingFont, fontSize: greetingSize),
//           pw.SizedBox(height: 8),
//           pw.Row(
//             crossAxisAlignment: pw.CrossAxisAlignment.center,
//             children: [
//               pw.Expanded(child: _pdfText(text, font, fontSize: 8)),
//               pw.SizedBox(width: 10),
//               pw.SizedBox(
//                 width: 145,
//                 child: _signatureCell(
//                   font,
//                   signature == null ? '' : signature['role_title'].toString(),
//                   signature?['signer_name']?.toString() ?? '',
//                   caption,
//                   height: 42,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   static pw.Widget _signatureCell(
//     pw.Font font,
//     String title,
//     String signer,
//     String caption, {
//     double height = 48,
//   }) {
//     return pw.Container(
//       height: height,
//       padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 7),
//       child: pw.Column(
//         mainAxisAlignment: pw.MainAxisAlignment.center,
//         children: [
//           _pdfText(title, font, fontSize: 7, textAlign: pw.TextAlign.center),
//           pw.SizedBox(height: 2),
//           _pdfText(
//             signer.isEmpty ? caption : signer,
//             font,
//             fontSize: 7,
//             textAlign: pw.TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
// }
