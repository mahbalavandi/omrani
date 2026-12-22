import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/configured_persian_date_picker.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/features/documents/screens/document_pdf_service.dart';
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
  int? _filterUnitSignerId;
  String? _filterPaymentStatus;
  bool _isLoading = true;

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
            matches.add({
              'receipt': receipt,
              'work_item_title': workItem['title']?.toString() ?? '',
            });
          }
        }
      } on FormatException {
        continue;
      }
    }
    return matches;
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
      final action = await showDialog<String>(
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
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('مشخصه')),
                          DataColumn(label: Text('مقدار')),
                        ],
                        rows: [
                          _documentDetailRow(
                            'ذینفع',
                            details['person_name']?.toString() ?? '—',
                          ),
                          _documentDetailRow(
                            'سال مالی و تاریخ',
                            '${details['fiscal_year_title'] ?? '—'} | ${details['document_date'] ?? '—'}',
                          ),
                          _documentDetailRow(
                            'شماره سند حسابداری',
                            details['accounting_document_number']
                                    ?.toString()
                                    .trim()
                                    .isNotEmpty ==
                                true
                                ? details['accounting_document_number']
                                      .toString()
                                : '—',
                          ),
                          _documentDetailRow(
                            'مبلغ کل',
                            '${_amountFormat.format(amount)} ریال',
                          ),
                          _documentDetailRow(
                            'شرح سند',
                            details['description']?.toString() ?? '—',
                          ),
                          _documentDetailRow(
                            'کد رهگیری پرداخت',
                            details['payment_tracking_code']
                                    ?.toString()
                                    .trim()
                                    .isNotEmpty ==
                                true
                                ? details['payment_tracking_code'].toString()
                                : '—',
                          ),
                          _documentDetailRow(
                            'تاریخ پرداخت',
                            details['payment_date']?.toString() ?? '—',
                          ),
                          _documentDetailRow(
                            'توضیحات پرداخت',
                            details['payment_notes']?.toString() ?? '—',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ردیف‌های سند',
                      style: Theme.of(dialogContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Text('ردیفی برای نمایش وجود ندارد.')
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('خدمات/خرید')),
                            DataColumn(label: Text('طرح / پروژه')),
                            DataColumn(label: Text('منبع / فصل / نوع پرداخت')),
                            DataColumn(label: Text('مبلغ (ریال)')),
                            DataColumn(label: Text('شرح ردیف')),
                          ],
                          rows: [
                            for (final item in items)
                              DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      item['work_item_title']?.toString() ??
                                          '—',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${item['design_title'] ?? '—'} / ${item['project_title'] ?? '—'}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      '${item['resource_title'] ?? '—'} / ${item['fasl_title'] ?? '—'} / ${item['payment_type_title'] ?? '—'}',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      _amountFormat.format(
                                        (item['amount'] as num).toDouble(),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(item['description']?.toString() ?? ''),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('بستن'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pop(dialogContext, 'payment'),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('اطلاعات پرداخت'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pop(dialogContext, 'delete'),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('حذف'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.pop(dialogContext, 'edit'),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('ویرایش'),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (action == 'edit') {
        await _editDocument(document);
      } else if (action == 'payment') {
        await _editPaymentDetails(document);
      } else if (action == 'delete') {
        await _deleteDocument(document);
      }
    } catch (error) {
      _showMessage('نمایش جزئیات سند ناموفق بود: $error', isError: true);
    }
  }

  DataRow _documentDetailRow(String label, String value) => DataRow(
    cells: [DataCell(Text(label)), DataCell(Text(value.isEmpty ? '—' : value))],
  );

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
    for (final document in _documents) {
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
      ].whereType<Object>().join(' ').toLowerCase();
      return normalizeDigits(searchable).contains(normalizeDigits(query));
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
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
                        const filterStyle = TextStyle(fontSize: 13);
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
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر سال مالی',
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه سال‌ها',
                                      textAlign: TextAlign.right,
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
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterFiscalYearId = value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(230),
                              child: DropdownButtonFormField<int?>(
                                initialValue: _filterUnitSignerId,
                                isExpanded: true,
                                style: filterStyle,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر واحد بهره‌بردار',
                                ),
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه واحدها',
                                      textAlign: TextAlign.right,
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
                                      ),
                                    ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterUnitSignerId = value,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(185),
                              child: DropdownButtonFormField<String?>(
                                initialValue: _filterPaymentStatus,
                                isExpanded: true,
                                style: filterStyle,
                                decoration: decoration.copyWith(
                                  labelText: 'فیلتر ثبت پرداخت',
                                ),
                                items: const [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'همه اسناد',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DropdownMenuItem<String?>(
                                    value: 'recorded',
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'دارای اطلاعات پرداخت',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                  DropdownMenuItem<String?>(
                                    value: 'unrecorded',
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      'بدون اطلاعات پرداخت',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                                onChanged: (value) => setState(
                                  () => _filterPaymentStatus = value,
                                ),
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
                                    ListTile(
                                      dense: true,
                                      minVerticalPadding: 8,
                                      contentPadding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            12,
                                            6,
                                            12,
                                            6,
                                          ),
                                      onTap: () =>
                                          _showDocumentDetails(document),
                                      title: Text(
                                        'سند ${document['document_number']} - ${document['person_name']}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'تاریخ: ${document['document_date']}'
                                        ' | سال مالی: ${document['fiscal_year_title']}'
                                        ' | مبلغ: ${_amountFormat.format(amount)} ریال'
                                        '${_hasPaymentDetails(document) ? ' | اطلاعات پرداخت ثبت شده' : ' | اطلاعات پرداخت ثبت نشده'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Wrap(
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
