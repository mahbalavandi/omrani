import 'dart:typed_data';

import 'package:intl/intl.dart' as intl;
import 'package:pdf/pdf.dart';
import 'package:pdf_text_shaper/pdf_text_shaper.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/pdf_runtime.dart';
import 'package:tankhah/core/utils/persian_pdf_text.dart';
import 'package:tankhah/features/documents/screens/document_pdf_service.dart';
import 'package:tankhah/models/work_item_details.dart';

class FilteredListPrintField {
  final String key;
  final String title;

  const FilteredListPrintField({required this.key, required this.title});
}

class FilteredListPdfService {
  FilteredListPdfService._();

  static List<DocumentPaperSize> get paperSizes => DocumentPdfService.paperSizes;

  static const documentsSettingKey = 'print.documents.fields';
  static const workItemsSettingKey = 'print.work_items.fields';
  static const documentsPaperSizeSettingKey = 'print.documents.paper_size';
  static const workItemsPaperSizeSettingKey = 'print.work_items.paper_size';
  static const documentsTitleSettingKey = 'print.documents.title';
  static const workItemsTitleSettingKey = 'print.work_items.title';
  static const documentsOrientationSettingKey = 'print.documents.orientation';
  static const workItemsOrientationSettingKey = 'print.work_items.orientation';

  static const portraitOrientation = 'portrait';
  static const landscapeOrientation = 'landscape';

  static const documentFields = <FilteredListPrintField>[
    FilteredListPrintField(key: 'document_number', title: 'شماره سند'),
    FilteredListPrintField(
      key: 'accounting_document_number',
      title: 'شماره سند حسابداری',
    ),
    FilteredListPrintField(key: 'document_date', title: 'تاریخ سند'),
    FilteredListPrintField(key: 'fiscal_year_title', title: 'سال مالی'),
    FilteredListPrintField(key: 'person_name', title: 'ذینفع'),
    FilteredListPrintField(key: 'national_id', title: 'کد/شناسه ملی'),
    FilteredListPrintField(key: 'work_item_kind', title: 'نوع خدمات/خرید'),
    FilteredListPrintField(key: 'description', title: 'شرح سند'),
    FilteredListPrintField(key: 'total_amount', title: 'مبلغ کل (ریال)'),
    FilteredListPrintField(
      key: 'payment_tracking_code',
      title: 'کد رهگیری پرداخت',
    ),
    FilteredListPrintField(key: 'payment_date', title: 'تاریخ پرداخت'),
  ];

  static const workItemFields = <FilteredListPrintField>[
    FilteredListPrintField(key: 'title', title: 'عنوان خدمات/خرید'),
    FilteredListPrintField(key: 'kind', title: 'نوع'),
    FilteredListPrintField(key: 'fiscal_year_title', title: 'سال مالی'),
    FilteredListPrintField(key: 'person_name', title: 'ذینفع'),
    FilteredListPrintField(key: 'operating_unit', title: 'واحد بهره‌بردار'),
    FilteredListPrintField(key: 'unit_manager_name', title: 'مدیر واحد'),
    FilteredListPrintField(key: 'description', title: 'شرح'),
    FilteredListPrintField(key: 'total_amount', title: 'مبلغ کل (ریال)'),
    FilteredListPrintField(key: 'paid_amount', title: 'پرداخت‌شده (ریال)'),
    FilteredListPrintField(key: 'remaining_amount', title: 'مانده (ریال)'),
    FilteredListPrintField(key: 'status', title: 'وضعیت پرداخت'),
  ];

  static const Map<String, Set<String>> _defaults = {
    'documents': {
      'document_number',
      'document_date',
      'person_name',
      'description',
      'total_amount',
    },
    'work_items': {
      'title',
      'kind',
      'person_name',
      'operating_unit',
      'total_amount',
      'paid_amount',
      'remaining_amount',
    },
  };

  static List<FilteredListPrintField> fieldsFor(String listKey) {
    return switch (listKey) {
      'documents' => documentFields,
      'work_items' => workItemFields,
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String settingKeyFor(String listKey) {
    return switch (listKey) {
      'documents' => documentsSettingKey,
      'work_items' => workItemsSettingKey,
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String paperSizeSettingKeyFor(String listKey) {
    return switch (listKey) {
      'documents' => documentsPaperSizeSettingKey,
      'work_items' => workItemsPaperSizeSettingKey,
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String titleSettingKeyFor(String listKey) {
    return switch (listKey) {
      'documents' => documentsTitleSettingKey,
      'work_items' => workItemsTitleSettingKey,
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String orientationSettingKeyFor(String listKey) {
    return switch (listKey) {
      'documents' => documentsOrientationSettingKey,
      'work_items' => workItemsOrientationSettingKey,
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String defaultTitleFor(String listKey) {
    return switch (listKey) {
      'documents' => 'فهرست اسناد صادرشده',
      'work_items' => 'فهرست خدمات و خریدها',
      _ => throw ArgumentError.value(
        listKey,
        'listKey',
        'فهرست چاپ ناشناخته است.',
      ),
    };
  }

  static String selectedTitle(Map<String, String> settings, String listKey) {
    final title = settings[titleSettingKeyFor(listKey)]?.trim();
    return title == null || title.isEmpty ? defaultTitleFor(listKey) : title;
  }

  static String selectedOrientation(
    Map<String, String> settings,
    String listKey,
  ) {
    final orientation = settings[orientationSettingKeyFor(listKey)];
    return orientation == portraitOrientation
        ? portraitOrientation
        : landscapeOrientation;
  }

  static PdfPageFormat pageFormat(
    Map<String, String> settings,
    String listKey,
  ) {
    final format = DocumentPdfService.pageFormatForKey(
      selectedPaperSize(settings, listKey),
    );
    return selectedOrientation(settings, listKey) == portraitOrientation
        ? format.portrait
        : format.landscape;
  }

  static String selectedPaperSize(
    Map<String, String> settings,
    String listKey,
  ) {
    final configuredSizes = [
      settings[paperSizeSettingKeyFor(listKey)],
      settings['pdf.paper_size'],
      'a4',
    ];
    for (final paperSize in configuredSizes) {
      if (paperSize != null &&
          DocumentPdfService.paperSizes.any((size) => size.key == paperSize)) {
        return paperSize;
      }
    }
    return 'a4';
  }

  static Set<String> selectedFieldKeys(
    Map<String, String> settings,
    String listKey,
  ) {
    final fields = fieldsFor(listKey);
    final stored = settings[settingKeyFor(listKey)];
    if (stored == null) return {..._defaults[listKey]!};
    final allowed = fields.map((field) => field.key).toSet();
    return stored
        .split(',')
        .map((key) => key.trim())
        .where((key) => key.isNotEmpty && allowed.contains(key))
        .toSet();
  }

  static Future<void> printDocuments({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) => _printList(
    listKey: 'documents',
    rows: rows,
    settings: settings,
  );

  static Future<void> printWorkItems({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) => _printList(
    listKey: 'work_items',
    rows: rows,
    settings: settings,
  );

  static Future<void> _printList({
    required String listKey,
    required List<Map<String, dynamic>> rows,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final fieldKeys = selectedFieldKeys(config, listKey);
    if (fieldKeys.isEmpty) {
      throw StateError('برای چاپ، دست‌کم یک فیلد را در تنظیمات انتخاب کنید.');
    }

    final bytes = await buildListPdf(
      listKey: listKey,
      title: selectedTitle(config, listKey),
      rows: rows,
      fieldKeys: fieldKeys,
      settings: config,
    );
    final fileName = listKey == 'documents'
        ? 'فهرست-اسناد-صادرشده.pdf'
        : 'فهرست-خدمات-و-خریدها.pdf';
    await Printing.layoutPdf(
      name: fileName,
      format: pageFormat(config, listKey),
      onLayout: (_) async => bytes,
    );
  }

  static Future<Uint8List> buildListPdf({
    required String listKey,
    required String title,
    required List<Map<String, dynamic>> rows,
    required Set<String> fieldKeys,
    required Map<String, String> settings,
  }) async {
    final config = {...DatabaseService.defaultAppSettings, ...settings};
    final fontKeys = {
      DocumentPdfService.defaultFontKey,
      config['pdf.report.heading.font'] ?? DocumentPdfService.defaultFontKey,
      config['pdf.report.table.header.font'] ??
          DocumentPdfService.defaultFontKey,
      config['pdf.report.table.body.font'] ?? DocumentPdfService.defaultFontKey,
    };
    final fontBytes = await PdfFontStore.load(fontKeys);
    final request = _FilteredListRequest(
      listKey: listKey,
      title: title,
      rows: [for (final row in rows) Map<String, dynamic>.from(row)],
      fields: [
        for (final field in fieldsFor(listKey))
          if (fieldKeys.contains(field.key)) (field.key, field.title),
      ],
      settings: Map<String, String>.of(config),
      fontBytes: fontBytes,
    );
    return runPdfJob(() => _render(request));
  }

  static Future<Uint8List> _render(_FilteredListRequest request) async {
    final fonts = {
      for (final entry in request.fontBytes.entries)
        entry.key: ShapedFont.fromBytes(entry.value, name: entry.key),
    };
    try {
      final config = request.settings;
      final headingKey =
          config['pdf.report.heading.font'] ??
          DocumentPdfService.defaultFontKey;
      final headerKey =
          config['pdf.report.table.header.font'] ??
          DocumentPdfService.defaultFontKey;
      final bodyKey =
          config['pdf.report.table.body.font'] ??
          DocumentPdfService.defaultFontKey;
      ShapedFont font(String key) =>
          fonts[key] ?? (throw StateError('فونت PDF «$key» بارگذاری نشده است.'));
      double size(String key, double fallback) =>
          double.tryParse(config[key] ?? '') ?? fallback;

      final headingFont = font(headingKey);
      final headerFont = font(headerKey);
      final bodyFont = font(bodyKey);
      final text = PersianPdfText.fromConfig(config);
      final amountFormat = intl.NumberFormat('#,###');
      final tableRows = [
        for (final row in request.rows)
          [
            for (final field in request.fields)
              _fieldValue(
                request.listKey,
                field.$1,
                row,
                amountFormat,
              ),
          ],
      ];
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: pageFormat(config, request.listKey),
          margin: const pw.EdgeInsets.all(24),
          theme: pw.ThemeData.withFont(
            base: bodyFont.pdfFont,
            bold: headerFont.pdfFont,
          ),
          textDirection: pw.TextDirection.rtl,
          maxPages: 2000,
          build: (context) => [
            pw.Center(
              child: text.text(
                request.title,
                headingFont,
                fontSize: size('pdf.report.heading.size', 16),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Center(
              child: text.text(
                'تعداد موارد: ${amountFormat.format(request.rows.length)}',
                bodyFont,
                fontSize: size('pdf.report.table.body.size', 8),
                textAlign: pw.TextAlign.center,
              ),
            ),
            pw.SizedBox(height: 12),
            if (request.rows.isEmpty)
              pw.Center(
                child: text.text(
                  'موردی برای چاپ وجود ندارد.',
                  bodyFont,
                  fontSize: size('pdf.report.table.body.size', 8),
                  textAlign: pw.TextAlign.center,
                ),
              )
            else
              text.table(
                headers: [for (final field in request.fields) field.$2],
                rows: tableRows,
                columnWidths: [
                  for (var index = 0; index < request.fields.length; index++)
                    pw.FlexColumnWidth(1),
                ],
                headerFont: headerFont,
                headerSize: size('pdf.report.table.header.size', 8),
                bodyFont: bodyFont,
                bodySize: size('pdf.report.table.body.size', 8),
                borderWidth: 0.4,
                borderColor: PdfColors.grey600,
                stripedRows: true,
                repeatHeader: true,
              ),
          ],
        ),
      );
      return await pdf.save();
    } finally {
      for (final font in fonts.values) {
        font.dispose();
      }
    }
  }

  static String _fieldValue(
    String listKey,
    String fieldKey,
    Map<String, dynamic> row,
    intl.NumberFormat amountFormat,
  ) {
    if (listKey == 'work_items' &&
        const {
          'total_amount',
          'paid_amount',
          'remaining_amount',
        }.contains(fieldKey)) {
      return _amount(row[fieldKey], amountFormat);
    }
    final value = switch ((listKey, fieldKey)) {
      ('documents', 'work_item_kind') => _documentWorkItemKinds(row),
      ('documents', 'total_amount') => _amount(row[fieldKey], amountFormat),
      ('work_items', 'kind') => _workItemKind(row['details_json']?.toString()),
      ('work_items', 'status') =>
        (row['remaining_amount'] as num? ?? 0) <= 0
            ? 'تسویه‌شده'
            : 'نیازمند پرداخت',
      _ => row[fieldKey]?.toString() ?? '',
    };
    return value;
  }

  static String _amount(Object? value, intl.NumberFormat format) =>
      value is num ? format.format(value) : '';

  static String _workItemKind(String? detailsJson) {
    try {
      return WorkItemDetails.kindFromJson(detailsJson) == WorkItemKind.purchase
          ? 'خرید'
          : 'خدمات';
    } on FormatException {
      return 'خدمات';
    }
  }

  static String _documentWorkItemKinds(Map<String, dynamic> document) {
    final workItems =
        document['related_work_items'] as List? ?? const <Object?>[];
    final kinds = <String>{};
    for (final workItem in workItems) {
      if (workItem is! Map<String, dynamic>) continue;
      try {
        final kind = WorkItemDetails.kindFromJson(
          workItem['details_json']?.toString(),
        );
        kinds.add(kind == WorkItemKind.purchase ? 'خرید' : 'خدمات');
      } on FormatException {
        continue;
      }
    }
    return kinds.join('، ');
  }
}

class _FilteredListRequest {
  const _FilteredListRequest({
    required this.listKey,
    required this.title,
    required this.rows,
    required this.fields,
    required this.settings,
    required this.fontBytes,
  });

  final String listKey;
  final String title;
  final List<Map<String, dynamic>> rows;
  final List<(String, String)> fields;
  final Map<String, String> settings;
  final Map<String, Uint8List> fontBytes;
}
