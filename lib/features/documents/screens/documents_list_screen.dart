import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/configured_persian_date_picker.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';
import 'package:tankhah/features/documents/screens/document_pdf_service.dart';
import 'package:tankhah/features/documents/screens/filtered_list_pdf_service.dart';
import 'package:tankhah/features/documents/screens/issue_document_screen.dart';
import 'package:tankhah/features/documents/widgets/purchase_receipt_summary_dialog.dart';
import 'package:tankhah/models/work_item_details.dart';

class DocumentsListScreen extends StatefulWidget {
  final bool showAppBar;

  const DocumentsListScreen({super.key, this.showAppBar = true});

  @override
  State<DocumentsListScreen> createState() => _DocumentsListScreenState();
}

class _DocumentsListScreenState extends State<DocumentsListScreen> {
  final _amountFormat = intl.NumberFormat('#,###');
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _documents = [];
  int? _filterFiscalYearId;
  int? _filterDesignId;
  int? _filterUnitSignerId;
  int? _filterPersonId;
  String? _filterPaymentStatus;
  WorkItemKind? _filterWorkItemKind;
  bool _isLoading = true;
  bool _isPrintingFilteredList = false;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> refreshData() => _loadDocuments();

  Future<void> _loadDocuments() async {
    try {
      final documents = await DatabaseService.instance.getDocuments();
      if (!mounted) return;
      setState(() {
        _documents = documents;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('بارگذاری اسناد ناموفق بود: $error', isError: true);
    }
  }

  bool _isExportingPdf = false;
  Future<void> _outputDocument(
    Map<String, dynamic> document,
    PdfOutputAction action,
  ) async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);
    try {
      final service = DatabaseService.instance;
      final (data, settings) = await (
        service.getDocumentForPdf(document['id'] as int),
        service.getAppSettings(),
      ).wait;
      if (data == null) throw StateError('سند موردنظر پیدا نشد.');
      final details = data['document'] as Map<String, dynamic>;
      final items = (data['items'] as List).cast<Map<String, dynamic>>();
      final signatures = (data['signatures'] as List)
          .cast<Map<String, dynamic>>();

      await DocumentPdfService.printAccountingDocument(
        action: action,
        fiscalYear: details['fiscal_year_title']?.toString() ?? '',
        docNumber: details['document_number']?.toString() ?? '',
        docDate: details['document_date']?.toString() ?? '',
        personName: details['person_name']?.toString() ?? '',
        nationalId: details['national_id']?.toString() ?? '',
        bankName: details['bank_name']?.toString() ?? '',
        accountNumber: details['account_number']?.toString() ?? '',
        shebaNumber: details['sheba_number']?.toString() ?? '',
        description: details['description']?.toString() ?? '',
        items: items,
        signatures: signatures,
        settings: settings,
      );
    } catch (error) {
      _showMessage('تولید PDF ناموفق بود: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _printFilteredDocuments(
    List<Map<String, dynamic>> documents,
  ) async {
    if (_isPrintingFilteredList || documents.isEmpty) return;
    setState(() => _isPrintingFilteredList = true);
    try {
      final settings = await DatabaseService.instance.getAppSettings();
      await FilteredListPdfService.printDocuments(
        rows: documents,
        settings: settings,
      );
    } catch (error) {
      _showMessage('چاپ فهرست اسناد ناموفق بود: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isPrintingFilteredList = false);
    }
  }

  Future<void> _editDocument(Map<String, dynamic> document) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => IssueDocumentScreen(documentId: document['id'] as int),
      ),
    );
    await _loadDocuments();
  }

  Future<void> _editPaymentDetails(Map<String, dynamic> document) async {
    final tracking = TextEditingController(
      text: document['payment_tracking_code']?.toString() ?? '',
    );
    final date = TextEditingController(
      text: document['payment_date']?.toString() ?? '',
    );
    Future<void> selectPaymentDate() async {
      var initialDate = Jalali.now();
      final parts = date.text.split('/');
      if (parts.length == 3) {
        final year = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final day = int.tryParse(parts[2]);
        if (year != null && month != null && day != null) {
          try {
            initialDate = Jalali(year, month, day);
          } on RangeError {
            initialDate = Jalali.now();
          }
        }
      }
      final selectedDate = await showConfiguredPersianDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: Jalali(1300),
        lastDate: Jalali(1500),
        locale: const Locale('fa', 'IR'),
        textDirection: TextDirection.rtl,
      );
      if (selectedDate != null) {
        date.text =
            '${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}';
      }
    }

    final notes = TextEditingController(
      text: document['payment_notes']?.toString() ?? '',
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('اطلاعات پرداخت'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tracking,
                  decoration: const InputDecoration(labelText: 'کد رهگیری'),
                ),
                TextField(
                  controller: date,
                  readOnly: true,
                  onTap: selectPaymentDate,
                  decoration: const InputDecoration(
                    labelText: 'تاریخ شمسی پرداخت',
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                ),
                TextField(
                  controller: notes,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'توضیحات پرداخت',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await DatabaseService.instance.updateDocumentPaymentDetails(
                    documentId: document['id'] as int,
                    trackingCode: tracking.text,
                    paymentDate: date.text,
                    notes: notes.text,
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  await _loadDocuments();
                } catch (error) {
                  _showMessage(
                    'ذخیره اطلاعات پرداخت ناموفق بود: $error',
                    isError: true,
                  );
                }
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    tracking.dispose();
    date.dispose();
    notes.dispose();
  }

  Future<void> _deleteDocument(Map<String, dynamic> document) async {
    final id = document['id'] as int;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف سند'),
          content: Text(
            'سند ${document['document_number']} از سال مالی '
            '${document['fiscal_year_title']} و همه ردیف‌های آن حذف شود؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حذف سند'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      await DatabaseService.instance.deleteDocument(id);
      await _loadDocuments();
      _showMessage('سند حذف شد.');
    } catch (error) {
      _showMessage('حذف سند ناموفق بود: $error', isError: true);
    }
  }

  List<Map<String, dynamic>> _matchingReceipts(
    Map<String, dynamic> document,
    String query,
  ) {
    if (query.isEmpty) return const [];
    final relatedItems = document['related_work_items'];
    if (relatedItems is! List) return const [];
    final matches = <Map<String, dynamic>>[];
    for (final linkedItem in relatedItems.whereType<Map>()) {
      final workItem = Map<String, dynamic>.from(linkedItem);
      try {
        final detailsJson = workItem['details_json']?.toString();
        if (WorkItemDetails.kindFromJson(detailsJson) !=
            WorkItemKind.purchase) {
          continue;
        }
        final receipts = WorkItemDetails.purchaseReceiptsFromJson(detailsJson);
        for (final receipt in receipts) {
          if (normalizeDigits(jsonEncode(receipt)).toLowerCase().contains(
            normalizeDigits(query).toLowerCase(),
          )) {
            final normalizedQuery = normalizeDigits(query.toLowerCase());
            final receiptRows = receipt['rows'] as List? ?? const [];
            final matchingRows = receiptRows.whereType<Map>().where((row) {
              return normalizeDigits(jsonEncode(row).toLowerCase()).contains(
                normalizedQuery,
              );
            }).toList();
            matches.add({
              'receipt': receipt,
              'work_item_title': workItem['title']?.toString() ?? '',
              'search_query': matchingRows.isEmpty ? '' : query,
            });
          }
        }
      } on FormatException {
        continue;
      }
    }
    return matches;
  }

  bool _hasWorkItemKind(
    List<dynamic> workItems,
    WorkItemKind kind,
  ) {
    for (final item in workItems.whereType<Map>()) {
      try {
        if (WorkItemDetails.kindFromJson(
              item['details_json']?.toString(),
            ) ==
            kind) {
          return true;
        }
      } on FormatException {
        continue;
      }
    }
    return false;
  }

  bool _hasPaymentDetails(Map<String, dynamic> document) =>
      (document['payment_tracking_code']?.toString().trim().isNotEmpty ??
          false) ||
      (document['payment_date']?.toString().trim().isNotEmpty ?? false);

  List<Map<String, dynamic>> get _fiscalYearFilterOptions {
    final years = <int, Map<String, dynamic>>{};
    for (final document in _documents) {
      final id = document['fiscal_year_id'];
      if (id is int) {
        years[id] = {
          'id': id,
          'title': document['fiscal_year_title']?.toString() ?? '',
        };
      }
    }
    return years.values.toList()
      ..sort((a, b) => a['title'].toString().compareTo(b['title'].toString()));
  }

  Future<void> _showDocumentDetails(Map<String, dynamic> document) async {
    try {
      final data = await DatabaseService.instance.getDocumentForPdf(
        document['id'] as int,
      );
      if (!mounted) return;
      if (data == null) throw StateError('سند موردنظر پیدا نشد.');
      final details = data['document'] as Map<String, dynamic>;
      final items = (data['items'] as List).cast<Map<String, dynamic>>();
      final amount = (details['total_amount'] as num).toDouble();
      final screenSize = MediaQuery.sizeOf(context);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('جزئیات سند ${details['document_number']}'),
            content: SizedBox(
              width: screenSize.width * 0.9 > 1100
                  ? 1100
                  : screenSize.width * 0.9,
              height: screenSize.height * 0.65 > 560
                  ? 560
                  : screenSize.height * 0.65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 16,
                            runSpacing: 4,
                            children: [
                              _documentSummaryField(
                                'ذینفع',
                                details['person_name']?.toString(),
                              ),
                              _documentSummaryField(
                                'سال مالی',
                                details['fiscal_year_title']?.toString(),
                              ),
                              _documentSummaryField(
                                'تاریخ',
                                details['document_date']?.toString(),
                              ),
                              _documentSummaryField(
                                'جمع کل',
                                '${_amountFormat.format(amount)} ریال',
                              ),
                              _documentSummaryField(
                                'شماره حسابداری',
                                details['accounting_document_number']
                                    ?.toString(),
                              ),
                            ],
                          ),
                          if ((details['description']?.toString().trim() ??
                                  '')
                              .isNotEmpty ||
                              (details['payment_tracking_code']
                                          ?.toString()
                                          .trim() ??
                                      '')
                                  .isNotEmpty ||
                              (details['payment_date']?.toString().trim() ??
                                      '')
                                  .isNotEmpty ||
                              (details['payment_notes']?.toString().trim() ??
                                      '')
                                  .isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              [
                                if ((details['description']
                                            ?.toString()
                                            .trim() ??
                                        '')
                                    .isNotEmpty)
                                  'شرح: ${details['description']}',
                                if ((details['payment_tracking_code']
                                            ?.toString()
                                            .trim() ??
                                        '')
                                    .isNotEmpty)
                                  'کد رهگیری: ${details['payment_tracking_code']}',
                                if ((details['payment_date']
                                            ?.toString()
                                            .trim() ??
                                        '')
                                    .isNotEmpty)
                                  'تاریخ پرداخت: ${details['payment_date']}',
                                if ((details['payment_notes']
                                            ?.toString()
                                            .trim() ??
                                        '')
                                    .isNotEmpty)
                                  'توضیحات پرداخت: ${details['payment_notes']}',
                              ].join(' | '),
                              softWrap: true,
                              style: Theme.of(dialogContext).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ردیف‌های سند',
                    style: Theme.of(dialogContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _documentItemsTable(
                    context: dialogContext,
                    rows: const [],
                    isHeader: true,
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(
                            child: Text('ردیفی برای نمایش وجود ندارد.'),
                          )
                        : SingleChildScrollView(
                            child: _documentItemsTable(
                              context: dialogContext,
                              rows: items,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('بستن'),
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      _showMessage('نمایش جزئیات سند ناموفق بود: $error', isError: true);
    }
  }

  Widget _documentSummaryField(String label, String? rawValue) {
    final value = rawValue?.trim();
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodySmall,
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: value == null || value.isEmpty ? '—' : value),
        ],
      ),
      softWrap: true,
    );
  }

  Widget _documentItemsTable({
    required BuildContext context,
    required List<Map<String, dynamic>> rows,
    bool isHeader = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final List<List<String>> values = isHeader
        ? const [
            [
              'خدمات/خرید',
              'طرح / پروژه / منبع / فصل / روش پرداخت',
              'مبلغ (ریال)',
              'شرح ردیف',
            ],
          ]
        : rows.map((item) {
            return [
              item['work_item_title']?.toString() ?? '—',
              '${item['design_title'] ?? '—'} / ${item['project_title'] ?? '—'} / '
                  '${item['resource_title'] ?? '—'} / ${item['fasl_title'] ?? '—'} / '
                  '${item['payment_type_title'] ?? '—'}',
              _amountFormat.format((item['amount'] as num).toDouble()),
              item['description']?.toString().trim().isNotEmpty == true
                  ? item['description'].toString()
                  : '—',
            ];
          }).toList();
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.05),
        1: FlexColumnWidth(2.1),
        2: FlexColumnWidth(0.85),
        3: FlexColumnWidth(1.3),
        4: FlexColumnWidth(0.65),
      },
      border: TableBorder(
        horizontalInside: BorderSide(color: colorScheme.outlineVariant),
        bottom: BorderSide(color: colorScheme.outlineVariant),
      ),
      children: [
        for (var index = 0; index < values.length; index++)
          TableRow(
            decoration: isHeader
                ? BoxDecoration(color: colorScheme.surfaceContainerHighest)
                : null,
            children: [
              for (final value in values[index])
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    value,
                    softWrap: true,
                    textAlign: TextAlign.right,
                    style: isHeader
                        ? Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          )
                        : Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: isHeader
                    ? Text(
                        'جزئیات',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      )
                    : IconButton(
                        tooltip: 'نمایش جزئیات خدمات/خرید',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            _showDocumentWorkItemDetails(rows[index]),
                        icon: const Icon(Icons.visibility_outlined),
                      ),
              ),
            ],
          ),
      ],
    );
  }

  double _detailAmount(dynamic value) {
    if (value is num) return value.toDouble();
    return parseCurrencyAmount(value?.toString() ?? '') ?? 0;
  }

  double _purchaseRowBase(Map<String, dynamic> row) {
    final storedAmount = row['amount'];
    if (storedAmount != null) return _detailAmount(storedAmount);
    return _detailAmount(row['quantity']) * _detailAmount(row['unit_rate']);
  }

  double _detailRowTotal(Map<String, dynamic> row) =>
      _detailAmount(row['amount']) +
      _detailAmount(row['vat_amount']) +
      _detailAmount(row['charges_amount']) -
      _detailAmount(row['discount_amount']);

  double _purchaseDetailRowTotal(Map<String, dynamic> row) =>
      _purchaseRowBase(row) +
      _detailAmount(row['vat_amount']) +
      _detailAmount(row['charges_amount']) -
      _detailAmount(row['discount_amount']);

  Widget _multilineDetailsTable(
    BuildContext context, {
    required List<String> headers,
    required List<List<String>> rows,
    required Map<int, TableColumnWidth> columnWidths,
    bool headerOnly = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final tableRows = headerOnly ? [headers] : rows;
    return Table(
      columnWidths: columnWidths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: colors.outlineVariant),
        bottom: BorderSide(color: colors.outlineVariant),
      ),
      children: [
        for (var rowIndex = 0; rowIndex < tableRows.length; rowIndex++)
          TableRow(
            decoration: BoxDecoration(
              color: headerOnly
                  ? colors.surfaceContainerHighest
                  : rowIndex.isEven
                  ? colors.surfaceContainerLow
                  : colors.surface,
            ),
            children: [
              for (final value in tableRows[rowIndex])
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    value,
                    softWrap: true,
                    textAlign: TextAlign.right,
                    style: headerOnly
                        ? Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          )
                        : Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _showDocumentWorkItemDetails(
    Map<String, dynamic> item,
  ) async {
    final rawDetails = item['work_item_details_json']?.toString();
    try {
      final kind = WorkItemDetails.kindFromJson(rawDetails);
      if (kind == WorkItemKind.service) {
        final rows = WorkItemDetails.serviceRowsFromJson(rawDetails);
        final tableRows = [
          for (var index = 0; index < rows.length; index++)
            [
              '${index + 1}',
              rows[index]['title']?.toString() ?? '—',
              [
                'مبلغ پایه: ${_amountFormat.format(_detailAmount(rows[index]['amount']))}',
                'مالیات: ${_amountFormat.format(_detailAmount(rows[index]['vat_amount']))}',
                'عوارض: ${_amountFormat.format(_detailAmount(rows[index]['charges_amount']))}',
                'تخفیف: ${_amountFormat.format(_detailAmount(rows[index]['discount_amount']))}',
              ].join('\n'),
              _amountFormat.format(_detailRowTotal(rows[index])),
            ],
        ];
        final total = rows.fold<double>(
          0,
          (sum, row) => sum + _detailRowTotal(row),
        );
        final screenSize = MediaQuery.sizeOf(context);
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text('جزئیات خدمات: ${item['work_item_title'] ?? ''}'),
              content: SizedBox(
                width: math.min(screenSize.width * 0.9, 1000.0).toDouble(),
                height: math.min(screenSize.height * 0.65, 560.0).toDouble(),
                child: Column(
                  children: [
                    _multilineDetailsTable(
                      dialogContext,
                      headers: const [
                        'ردیف',
                        'شرح خدمت',
                        'جزئیات مبالغ (ریال)',
                        'جمع کل ردیف (ریال)',
                      ],
                      rows: const [],
                      columnWidths: const {
                        0: FlexColumnWidth(0.45),
                        1: FlexColumnWidth(1.5),
                        2: FlexColumnWidth(1.8),
                        3: FlexColumnWidth(1.0),
                      },
                      headerOnly: true,
                    ),
                    Expanded(
                      child: rows.isEmpty
                          ? const Center(
                              child: Text('جزئیاتی برای نمایش وجود ندارد.'),
                            )
                          : SingleChildScrollView(
                              child: _multilineDetailsTable(
                                dialogContext,
                                headers: const [],
                                rows: tableRows,
                                columnWidths: const {
                                  0: FlexColumnWidth(0.45),
                                  1: FlexColumnWidth(1.5),
                                  2: FlexColumnWidth(1.8),
                                  3: FlexColumnWidth(1.0),
                                },
                              ),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'جمع کل خدمات: ${_amountFormat.format(total)} ریال',
                          style: Theme.of(dialogContext)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('بستن'),
                ),
              ],
            ),
          ),
        );
        return;
      }

      final receipts = WorkItemDetails.purchaseReceiptsFromJson(rawDetails);
      await _showPurchaseWorkItemDetails(item, receipts);
    } on FormatException catch (error) {
      _showMessage('خواندن جزئیات خدمات/خرید ناموفق بود: $error', isError: true);
    } catch (error) {
      _showMessage('نمایش جزئیات خدمات/خرید ناموفق بود: $error', isError: true);
    }
  }

  Future<void> _showPurchaseWorkItemDetails(
    Map<String, dynamic> item,
    List<Map<String, dynamic>> receipts,
  ) async {
    if (receipts.isEmpty) {
      _showMessage('برای این خرید قبضی ثبت نشده است.');
      return;
    }
    final screenSize = MediaQuery.sizeOf(context);
    final searchController = TextEditingController();
    var selectedReceiptIndex = 0;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              final selectedReceipt = receipts[selectedReceiptIndex];
              final allRows = (selectedReceipt['rows'] as List? ?? const [])
                  .whereType<Map>()
                  .map((row) => Map<String, dynamic>.from(row))
                  .toList();
              final query = normalizeDigits(
                searchController.text.trim().toLowerCase(),
              );
              final visibleRows = allRows.where((row) {
                if (query.isEmpty) return true;
                return normalizeDigits(jsonEncode(row).toLowerCase())
                    .contains(query);
              }).toList();
              final tableRows = [
                for (var index = 0; index < visibleRows.length; index++)
                  [
                    '${index + 1}',
                    [
                      visibleRows[index]['name']?.toString() ?? '—',
                      if ((visibleRows[index]['code']?.toString().trim() ??
                              '')
                          .isNotEmpty)
                        'کد: ${visibleRows[index]['code']}',
                    ].join('\n'),
                    [
                      'مقدار: ${visibleRows[index]['quantity'] ?? '—'}',
                      'واحد: ${visibleRows[index]['unit'] ?? '—'}',
                      if ((visibleRows[index]['unit_code']
                                  ?.toString()
                                  .trim() ??
                              '')
                          .isNotEmpty)
                        'کد واحد: ${visibleRows[index]['unit_code']}',
                    ].join('\n'),
                    [
                      'نرخ واحد: ${_amountFormat.format(_detailAmount(visibleRows[index]['unit_rate']))}',
                      'مبلغ پایه: ${_amountFormat.format(_purchaseRowBase(visibleRows[index]))}',
                      'مالیات: ${_amountFormat.format(_detailAmount(visibleRows[index]['vat_amount']))}',
                      'عوارض: ${_amountFormat.format(_detailAmount(visibleRows[index]['charges_amount']))}',
                      'تخفیف: ${_amountFormat.format(_detailAmount(visibleRows[index]['discount_amount']))}',
                    ].join('\n'),
                    _amountFormat.format(
                      _purchaseDetailRowTotal(visibleRows[index]),
                    ),
                  ],
              ];
              final detailTable = Column(
                children: [
                  Text(
                    'اقلام قبض ${selectedReceipt['number']?.toString().trim().isNotEmpty == true ? selectedReceipt['number'] : 'بدون شماره'}'
                    '${selectedReceipt['date']?.toString().trim().isNotEmpty == true ? ' | تاریخ: ${selectedReceipt['date']}' : ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: searchController,
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                      labelText: 'جستجو در اقلام قبض',
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 8),
                  _multilineDetailsTable(
                    context,
                    headers: const [
                      'ردیف',
                      'نام و کد جنس',
                      'مقدار و واحد',
                      'جزئیات مبالغ (ریال)',
                      'جمع کل ردیف (ریال)',
                    ],
                    rows: const [],
                    columnWidths: const {
                      0: FlexColumnWidth(0.4),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(1.0),
                      3: FlexColumnWidth(1.6),
                      4: FlexColumnWidth(1.0),
                    },
                    headerOnly: true,
                  ),
                  Expanded(
                    child: visibleRows.isEmpty
                        ? const Center(
                            child: Text('قلمی با عبارت جستجو‌شده پیدا نشد.'),
                          )
                        : SingleChildScrollView(
                            child: _multilineDetailsTable(
                              context,
                              headers: const [],
                              rows: tableRows,
                              columnWidths: const {
                                0: FlexColumnWidth(0.4),
                                1: FlexColumnWidth(1.2),
                                2: FlexColumnWidth(1.0),
                                3: FlexColumnWidth(1.6),
                                4: FlexColumnWidth(1.0),
                              },
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'جمع کل قبض: ${_amountFormat.format(allRows.fold<double>(0, (sum, row) => sum + _purchaseDetailRowTotal(row)))} ریال',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              );
              final receiptPicker = ListView.builder(
                itemCount: receipts.length,
                itemBuilder: (context, index) {
                  final receipt = receipts[index];
                  final number = receipt['number']?.toString().trim();
                  final date = receipt['date']?.toString().trim();
                  return ListTile(
                    dense: true,
                    selected: index == selectedReceiptIndex,
                    title: Text(
                      'قبض ${index + 1} - ${number?.isNotEmpty == true ? number : 'بدون شماره'}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      date?.isNotEmpty == true ? 'تاریخ: $date' : 'بدون تاریخ',
                    ),
                    onTap: () => setDialogState(() {
                      selectedReceiptIndex = index;
                      searchController.clear();
                    }),
                  );
                },
              );
              return AlertDialog(
                title: Text('جزئیات خرید: ${item['work_item_title'] ?? ''}'),
                content: SizedBox(
                  width: math.min(screenSize.width * 0.92, 1200.0).toDouble(),
                  height: math.min(screenSize.height * 0.68, 600.0).toDouble(),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 620) {
                        return Column(
                          children: [
                            SizedBox(
                              height: 100,
                              child: receiptPicker,
                            ),
                            const Divider(height: 8),
                            Expanded(child: detailTable),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          SizedBox(width: 230, child: receiptPicker),
                          const VerticalDivider(width: 12),
                          Expanded(child: detailTable),
                        ],
                      );
                    },
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('بستن'),
                  ),
                ],
              );
            },
          ),
        ),
      );
    } finally {
      searchController.dispose();
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  List<Map<String, dynamic>> get _unitFilterOptions {
    final options = <int, Map<String, dynamic>>{};
    for (final document in _documentsForSelectedBudget()) {
      final workItems =
          document['related_work_items'] as List? ?? const <Object?>[];
      for (final workItem in workItems) {
        if (workItem is! Map<String, dynamic>) continue;
        final signerId = workItem['unit_signer_id'];
        final unit = workItem['operating_unit']?.toString().trim() ?? '';
        if (signerId is int && unit.isNotEmpty) {
          options[signerId] = workItem;
        }
      }
    }
    final result = options.values.toList()
      ..sort(
        (a, b) => (a['operating_unit'] as String).compareTo(
          b['operating_unit'] as String,
        ),
      );
    return result;
  }

  List<Map<String, dynamic>> get _personFilterOptions {
    final options = <int, Map<String, dynamic>>{};
    for (final document in _documentsForSelectedBudget()) {
      final id = document['person_id'];
      if (id is int) options[id] = document;
    }
    return options.values.toList()
      ..sort(
        (a, b) => (a['person_name']?.toString() ?? '').compareTo(
          b['person_name']?.toString() ?? '',
        ),
      );
  }

  List<Map<String, dynamic>> get _designFilterOptions {
    final options = <int, Map<String, dynamic>>{};
    for (final document in _documents) {
      if (_filterFiscalYearId != null &&
          document['fiscal_year_id'] != _filterFiscalYearId) {
        continue;
      }
      final workItems =
          document['related_work_items'] as List? ?? const <Object?>[];
      for (final workItem in workItems.whereType<Map<String, dynamic>>()) {
        final designId = workItem['design_id'];
        if (designId is int) {
          options[designId] = {
            'id': designId,
            'title': workItem['design_title']?.toString() ?? '',
            'short_title': workItem['design_short_title']?.toString() ?? '',
          };
        }
      }
    }
    return options.values.toList()
      ..sort((a, b) => a['title'].toString().compareTo(b['title'].toString()));
  }

  List<Map<String, dynamic>> _documentsForSelectedBudget() =>
      _documents.where((document) {
        if (_filterFiscalYearId != null &&
            document['fiscal_year_id'] != _filterFiscalYearId) {
          return false;
        }
        return _filterDesignId == null ||
            _documentHasDesign(document, _filterDesignId!);
      }).toList();

  bool _documentHasDesign(Map<String, dynamic> document, int designId) {
    final workItems =
        document['related_work_items'] as List? ?? const <Object?>[];
    return workItems.whereType<Map<String, dynamic>>().any(
      (workItem) => workItem['design_id'] == designId,
    );
  }

  List<String> _relatedWorkItemTitles(
    Map<String, dynamic> document,
    String field,
  ) {
    final workItems =
        document['related_work_items'] as List? ?? const <Object?>[];
    return workItems
        .whereType<Map<String, dynamic>>()
        .map((workItem) => workItem[field]?.toString().trim() ?? '')
        .where((title) => title.isNotEmpty)
        .toSet()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final visibleDocuments = _documents.where((document) {
      final workItems =
          document['related_work_items'] as List? ?? const <Object?>[];
      if (_filterFiscalYearId != null &&
          document['fiscal_year_id'] != _filterFiscalYearId) {
        return false;
      }
      if (_filterUnitSignerId != null &&
          !workItems.any(
            (workItem) =>
                workItem is Map<String, dynamic> &&
                workItem['unit_signer_id'] == _filterUnitSignerId,
          )) {
        return false;
      }
      if (_filterPersonId != null && document['person_id'] != _filterPersonId) {
        return false;
      }
      if (_filterWorkItemKind != null &&
          !_hasWorkItemKind(workItems, _filterWorkItemKind!)) {
        return false;
      }
      if (_filterPaymentStatus == 'recorded' &&
          !_hasPaymentDetails(document)) {
        return false;
      }
      if (_filterPaymentStatus == 'unrecorded' &&
          _hasPaymentDetails(document)) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = [
        document['document_number'],
        document['accounting_document_number'],
        document['person_name'],
        document['fiscal_year_title'],
        document['document_date'],
        document['description'],
        document['payment_tracking_code'],
        document['payment_date'],
        document['payment_notes'],
        document['item_search_text'],
        ...workItems
            .whereType<Map<String, dynamic>>()
            .expand(
              (workItem) => [
                workItem['design_title'],
                workItem['project_title'],
              ],
            ),
      ].whereType<Object>().join(' ').toLowerCase();
      return normalizeDigits(searchable).contains(normalizeDigits(query));
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: widget.showAppBar ? appNavigationDrawer(context) : null,
        appBar: widget.showAppBar
            ? AppBar(
                title: const Text('اسناد مالی ثبت‌شده'),
                actions: [
                  IconButton(
                    tooltip: 'به‌روزرسانی',
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadDocuments,
                  ),
                ],
              )
            : null,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final colors = Theme.of(context).colorScheme;
                        double fieldWidth(double preferred) =>
                            preferred < constraints.maxWidth
                            ? preferred
                            : constraints.maxWidth;
                        const decoration = InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        );
                        final filterStyle = TextStyle(
                          fontSize: 13,
                          color: colors.onSurface,
                        );
                        final dropdownTextStyle = TextStyle(
                          fontSize: 13,
                          color: colors.onSurface,
                        );
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SizedBox(
                              width: fieldWidth(320),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style: filterStyle,
                                textAlign: TextAlign.right,
                                decoration: decoration.copyWith(
                                  labelText:
                                      'جستجو در اسناد، واحد و خدمات/خرید',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                  prefixIcon: const Icon(Icons.search),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(160),
                              child: DropdownButtonFormField<int?>(
                                initialValue: _filterFiscalYearId,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر سال مالی',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<int?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه سال‌ها',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  for (final year in _fiscalYearFilterOptions)
                                    DropdownMenuItem<int?>(
                                      value: year['id'] as int,
                                      alignment:
                                          AlignmentDirectional.centerEnd,
                                      child: Text(
                                        year['title'].toString(),
                                        textAlign: TextAlign.right,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  _filterFiscalYearId = value;
                                  if (!_designFilterOptions.any(
                                    (design) => design['id'] == _filterDesignId,
                                  )) {
                                    _filterDesignId = null;
                                  }
                                  _filterUnitSignerId = null;
                                  _filterPersonId = null;
                                }),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(280),
                              child: DropdownButtonFormField<int?>(
                                key: ValueKey((
                                  _filterFiscalYearId,
                                  _filterDesignId,
                                )),
                                initialValue: _filterDesignId,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر طرح',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<int?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه طرح‌ها',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  for (final design in _designFilterOptions)
                                    DropdownMenuItem<int?>(
                                      value: design['id'] as int,
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Text(
                                        design['title'].toString(),
                                        textAlign: TextAlign.right,
                                        softWrap: true,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                selectedItemBuilder: (context) => [
                                  const Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه طرح‌ها',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  for (final design in _designFilterOptions)
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Text(
                                        (design['short_title']
                                                        ?.toString()
                                                        .trim()
                                                        .isNotEmpty ==
                                                    true
                                                ? design['short_title']
                                                : design['title'])
                                            .toString(),
                                        textAlign: TextAlign.right,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(() {
                                  _filterDesignId = value;
                                  _filterUnitSignerId = null;
                                  _filterPersonId = null;
                                }),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(230),
                              child: DropdownButtonFormField<int?>(
                                initialValue: _filterUnitSignerId,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر واحد بهره‌بردار',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<int?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه واحدها',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  for (final signer in _unitFilterOptions)
                                    DropdownMenuItem<int?>(
                                      value:
                                          signer['unit_signer_id'] as int,
                                      alignment:
                                          AlignmentDirectional.centerEnd,
                                      child: Text(
                                        '${signer['operating_unit']} - ${signer['unit_manager_name']}',
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterUnitSignerId = value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(220),
                              child: SearchableDropdownFormField<int>(
                                labelText: 'فیلتر ذینفع',
                                value: _filterPersonId ?? 0,
                                options: [
                                  const SearchableDropdownOption<int>(
                                    value: 0,
                                    title: 'همه ذینفعان',
                                  ),
                                  for (final person in _personFilterOptions)
                                    SearchableDropdownOption<int>(
                                      value: person['person_id'] as int,
                                      title: person['person_name'].toString(),
                                      subtitle:
                                          person['national_id']?.toString(),
                                    ),
                                ],
                                alternatingItemColors: true,
                                onChanged: (value) => setState(
                                  () => _filterPersonId = value == 0
                                      ? null
                                      : value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(185),
                              child: DropdownButtonFormField<String?>(
                                initialValue: _filterPaymentStatus,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر ثبت پرداخت',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه اسناد',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  DropdownMenuItem<String?>(
                                    value: 'recorded',
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'دارای اطلاعات پرداخت',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  DropdownMenuItem<String?>(
                                    value: 'unrecorded',
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'بدون اطلاعات پرداخت',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterPaymentStatus = value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(180),
                              child: DropdownButtonFormField<WorkItemKind?>(
                                initialValue: _filterWorkItemKind,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر نوع خدمات/خرید',
                                  labelStyle: TextStyle(
                                    color: colors.onSurface,
                                  ),
                                  floatingLabelStyle: TextStyle(
                                    color: colors.primary,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem<WorkItemKind?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه موارد',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  DropdownMenuItem<WorkItemKind?>(
                                    value: WorkItemKind.service,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'خدمات',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  DropdownMenuItem<WorkItemKind?>(
                                    value: WorkItemKind.purchase,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'خرید',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterWorkItemKind = value,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isPrintingFilteredList ||
                                      visibleDocuments.isEmpty
                                  ? null
                                  : () => _printFilteredDocuments(
                                      visibleDocuments,
                                    ),
                              icon: _isPrintingFilteredList
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.print_outlined),
                              label: Text(
                                _isPrintingFilteredList
                                    ? 'در حال آماده‌سازی...'
                                    : 'چاپ فهرست (${visibleDocuments.length})',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: visibleDocuments.isEmpty
                        ? Center(
                            child: Text(
                              _documents.isEmpty
                                  ? 'هنوز سندی ثبت نشده است.'
                                  : 'سندی با جستجو و فیلترهای انتخاب‌شده پیدا نشد.',
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: visibleDocuments.length,
                            itemBuilder: (context, index) {
                              final document = visibleDocuments[index];
                              final amount = (document['total_amount'] as num)
                                  .toDouble();
                              final matchingReceipts = _matchingReceipts(
                                document,
                                query,
                              );
                              final rowColor = index.isEven
                                  ? Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerLow
                                  : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest;
                              return AlternatingBorderCard(
                                color: rowColor,
                                borderColor: alternatingBorderColor(
                                  context,
                                  index,
                                  backgroundColor: rowColor,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    InkWell(
                                      onTap: () =>
                                          _showDocumentDetails(document),
                                      child: Padding(
                                        padding:
                                            const EdgeInsetsDirectional.fromSTEB(
                                              12,
                                              10,
                                              12,
                                              4,
                                            ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Text(
                                              'سند ${document['document_number']} - ${document['person_name']}',
                                              softWrap: true,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'تاریخ: ${document['document_date']}',
                                              softWrap: true,
                                            ),
                                            Text(
                                              'سال مالی: ${document['fiscal_year_title']}',
                                              softWrap: true,
                                            ),
                                            Text(
                                              'مبلغ: ${_amountFormat.format(amount)} ریال',
                                              softWrap: true,
                                            ),
                                            Text(
                                              'وضعیت پرداخت: ${_hasPaymentDetails(document) ? 'اطلاعات پرداخت ثبت شده' : 'اطلاعات پرداخت ثبت نشده'}',
                                              softWrap: true,
                                            ),
                                            for (final title
                                                in _relatedWorkItemTitles(
                                                  document,
                                                  'design_title',
                                                ))
                                              Text(
                                                'طرح: $title',
                                                softWrap: true,
                                              ),
                                            for (final title
                                                in _relatedWorkItemTitles(
                                                  document,
                                                  'project_title',
                                                ))
                                              Text(
                                                'پروژه: $title',
                                                softWrap: true,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            8,
                                            0,
                                            8,
                                            4,
                                          ),
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: Wrap(
                                          spacing: 0,
                                          children: [
                                          IconButton(
                                            tooltip: 'ویرایش سند',
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                  width: 40,
                                                  height: 40,
                                                ),
                                            padding: EdgeInsets.zero,
                                            onPressed: () =>
                                                _editDocument(document),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip:
                                                'ثبت کد رهگیری و تاریخ پرداخت',
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                  width: 40,
                                                  height: 40,
                                                ),
                                            padding: EdgeInsets.zero,
                                            onPressed: () =>
                                                _editPaymentDetails(document),
                                            icon: const Icon(
                                              Icons.fact_check_outlined,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'حذف سند',
                                            visualDensity:
                                                VisualDensity.compact,
                                            constraints:
                                                const BoxConstraints.tightFor(
                                                  width: 40,
                                                  height: 40,
                                                ),
                                            padding: EdgeInsets.zero,
                                            onPressed: () =>
                                                _deleteDocument(document),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                          ),
                                          PopupMenuButton<PdfOutputAction>(
                                            tooltip: 'چاپ یا اشتراک‌گذاری PDF',
                                            onSelected: (action) =>
                                                _outputDocument(
                                                  document,
                                                  action,
                                                ),
                                            itemBuilder: (_) => const [
                                              PopupMenuItem(
                                                value: PdfOutputAction.print,
                                                child: Text('چاپ مستقیم'),
                                              ),
                                              PopupMenuItem(
                                                value: PdfOutputAction.share,
                                                child: Text('اشتراک‌گذاری'),
                                              ),
                                            ],
                                            icon: const Icon(
                                              Icons.picture_as_pdf_outlined,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ),
                                    if (matchingReceipts.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsetsDirectional
                                            .only(
                                          start: 72,
                                          end: 12,
                                          bottom: 10,
                                        ),
                                        child: Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            for (final match in matchingReceipts)
                                              OutlinedButton.icon(
                                                onPressed: () =>
                                                    showPurchaseReceiptSummaryDialog(
                                                      context,
                                                      match['receipt']
                                                          as Map<
                                                            String,
                                                            dynamic
                                                          >,
                                                      title:
                                                          '${match['work_item_title']} | قبض ${match['receipt']['number']}',
                                                      searchQuery:
                                                          match['search_query']
                                                              ?.toString() ??
                                                          '',
                                                    ),
                                                icon: const Icon(
                                                  Icons.receipt_long,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  'قبض ${match['receipt']['number']}'
                                                  ' از ${match['work_item_title']}',
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
