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
  int? _filterUnitSignerId;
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
      if (_filterUnitSignerId != null &&
          !workItems.any(
            (workItem) =>
                workItem is Map<String, dynamic> &&
                workItem['unit_signer_id'] == _filterUnitSignerId,
          )) {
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
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText:
                            'جستجو در اسناد، واحد بهره‌بردار و خدمات/خرید',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: DropdownButtonFormField<int?>(
                      initialValue: _filterUnitSignerId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'فیلتر واحد بهره‌بردار',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('همه واحدها'),
                        ),
                        for (final signer in _unitFilterOptions)
                          DropdownMenuItem<int?>(
                            value: signer['unit_signer_id'] as int,
                            child: Text(
                              '${signer['operating_unit']} - ${signer['unit_manager_name']}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _filterUnitSignerId = value),
                    ),
                  ),
                  Expanded(
                    child: visibleDocuments.isEmpty
                        ? Center(
                            child: Text(
                              _documents.isEmpty
                                  ? 'هنوز سندی ثبت نشده است.'
                                  : 'سندی با عبارت جستجو پیدا نشد.',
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
                              return AlternatingBorderCard(
                                color: index.isEven
                                    ? Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerLow
                                    : Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest,
                                borderColor: alternatingBorderColor(
                                  context,
                                  index,
                                ),
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsetsDirectional.fromSTEB(
                                        16,
                                        8,
                                        16,
                                        8,
                                      ),
                                  title: Text(
                                    'سند ${document['document_number']} - ${document['person_name']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'تاریخ: ${document['document_date']} | سال مالی: ${document['fiscal_year_title']}\n'
                                          'مبلغ: ${_amountFormat.format(amount)} ریال'
                                          '${document['accounting_document_number'] == null || document['accounting_document_number'].toString().isEmpty ? '' : '\nشماره سند حسابداری: ${document['accounting_document_number']}'}'
                                          '${document['description'] == null || document['description'].toString().isEmpty ? '' : '\nشرح: ${document['description']}'}'
                                          '${document['payment_tracking_code'] == null || document['payment_tracking_code'].toString().isEmpty ? '' : '\nکد رهگیری: ${document['payment_tracking_code']}'}'
                                          '${document['payment_date'] == null || document['payment_date'].toString().isEmpty ? '' : ' | تاریخ پرداخت: ${document['payment_date']}'}',
                                        ),
                                        if (matchingReceipts.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Wrap(
                                              spacing: 8,
                                              runSpacing: 4,
                                              children: [
                                                for (
                                                  var receiptIndex = 0;
                                                  receiptIndex <
                                                      matchingReceipts.length;
                                                  receiptIndex++
                                                )
                                                  OutlinedButton.icon(
                                                    onPressed: () =>
                                                        showPurchaseReceiptSummaryDialog(
                                                          context,
                                                          matchingReceipts[receiptIndex]['receipt']
                                                              as Map<
                                                                String,
                                                                dynamic
                                                              >,
                                                          title:
                                                              '${matchingReceipts[receiptIndex]['work_item_title']} | قبض ${matchingReceipts[receiptIndex]['receipt']['number']}',
                                                        ),
                                                    icon: const Icon(
                                                      Icons.receipt_long,
                                                      size: 18,
                                                    ),
                                                    label: Text(
                                                      'قبض ${matchingReceipts[receiptIndex]['receipt']['number']}'
                                                      ' از ${matchingReceipts[receiptIndex]['work_item_title']}',
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  trailing: Wrap(
                                    spacing: 0,
                                    children: [
                                      IconButton(
                                        tooltip: 'ویرایش سند',
                                        onPressed: () =>
                                            _editDocument(document),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'ثبت کد رهگیری و تاریخ پرداخت',
                                        onPressed: () =>
                                            _editPaymentDetails(document),
                                        icon: const Icon(
                                          Icons.fact_check_outlined,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف سند',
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
                                            _outputDocument(document, action),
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
