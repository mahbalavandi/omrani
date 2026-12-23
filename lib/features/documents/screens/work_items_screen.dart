import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';
import 'package:tankhah/features/documents/screens/filtered_list_pdf_service.dart';
import 'package:tankhah/features/documents/widgets/purchase_receipt_summary_dialog.dart';
import 'package:tankhah/models/work_item_details.dart';

class WorkItemsScreen extends StatefulWidget {
  const WorkItemsScreen({super.key});

  @override
  State<WorkItemsScreen> createState() => _WorkItemsScreenState();
}

class _PurchaseRowDraft {
  final TextEditingController name;
  final FocusNode nameFocusNode = FocusNode();
  final TextEditingController code;
  final TextEditingController quantity;
  final TextEditingController unit;
  final TextEditingController unitCode;
  final TextEditingController unitRate;
  final TextEditingController vatAmount;
  final TextEditingController chargesAmount;
  final TextEditingController discountAmount;
  bool isEditing;

  _PurchaseRowDraft({
    required this.name,
    required this.code,
    required this.quantity,
    required this.unit,
    required this.unitCode,
    required this.unitRate,
    required this.vatAmount,
    required this.chargesAmount,
    required this.discountAmount,
    required this.isEditing,
  });

  void dispose() {
    name.dispose();
    nameFocusNode.dispose();
    code.dispose();
    quantity.dispose();
    unit.dispose();
    unitCode.dispose();
    unitRate.dispose();
    vatAmount.dispose();
    chargesAmount.dispose();
    discountAmount.dispose();
  }
}

class _PurchaseReceiptDraft {
  final TextEditingController number;
  final TextEditingController date;
  final List<_PurchaseRowDraft> rows;
  bool isExpanded;

  _PurchaseReceiptDraft({
    required this.number,
    required this.date,
    required this.rows,
    required this.isExpanded,
  });

  void dispose() {
    number.dispose();
    date.dispose();
    for (final row in rows) {
      row.dispose();
    }
  }
}

class _WorkItemsScreenState extends State<WorkItemsScreen> {
  final _amountFormat = intl.NumberFormat('#,###');
  List<Map<String, dynamic>> _persons = [];
  List<Map<String, dynamic>> _fiscalYears = [];
  List<Map<String, dynamic>> _unitSigners = [];
  List<Map<String, dynamic>> _workItems = [];
  int? _filterFiscalYearId;
  int? _filterUnitSignerId;
  WorkItemKind? _filterKind;
  int? _filterPersonId;
  bool _isLoading = true;
  bool _isPrintingFilteredList = false;
  bool _showSettled = false;
  bool _autoVatForServices = false;
  bool _autoVatForPurchases = false;
  double _serviceVatRate = 10;
  double _purchaseVatRate = 10;
  String? _clipboardKind;
  Map<String, dynamic>? _clipboardPayload;
  bool _clipboardIsCut = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> refreshData() => _loadData();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final service = DatabaseService.instance;
      final results = await Future.wait([
        service.getPersons(),
        service.getFiscalYears(),
        service.getSigners(),
        service.getWorkItems(),
        service.getAppSettings(),
      ]);
      if (!mounted) return;
      final settings = results[4] as Map<String, String>;
      final serviceVatRate = _readVatRate(settings, 'finance.service_vat_rate');
      final purchaseVatRate = _readVatRate(
        settings,
        'finance.purchase_vat_rate',
      );
      setState(() {
        _persons = results[0] as List<Map<String, dynamic>>;
        _fiscalYears = results[1] as List<Map<String, dynamic>>;
        _unitSigners = (results[2] as List<Map<String, dynamic>>)
            .where(
              (signer) => (signer['unit']?.toString().trim() ?? '').isNotEmpty,
            )
            .toList();
        _workItems = results[3] as List<Map<String, dynamic>>;
        _autoVatForServices = settings['finance.service_auto_vat'] == 'true';
        _autoVatForPurchases = settings['finance.purchase_auto_vat'] == 'true';
        _serviceVatRate = serviceVatRate;
        _purchaseVatRate = purchaseVatRate;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('بارگذاری خدمات/خریدها ناموفق بود: $error', isError: true);
    }
  }

  int? get _defaultFiscalYearId {
    for (final year in _fiscalYears) {
      if (year['is_active'] == 1) return year['id'] as int;
    }
    return _fiscalYears.isEmpty ? null : _fiscalYears.first['id'] as int;
  }

  double _readVatRate(Map<String, String> settings, String key) {
    final rate = parseCurrencyAmount(settings[key] ?? '');
    if (rate == null || !rate.isFinite || rate < 0 || rate > 100) {
      throw FormatException('نرخ مالیات ذخیره‌شده «$key» معتبر نیست.');
    }
    return rate;
  }

  Map<String, TextEditingController> _newServiceRow([
    Map<String, dynamic>? row,
  ]) {
    TextEditingController amountController(String key) {
      final value = row?[key];
      return TextEditingController(
        text: value is num
            ? _amountFormat.format(value)
            : value?.toString() ?? '',
      );
    }

    return {
      'title': TextEditingController(text: row?['title']?.toString() ?? ''),
      'amount': amountController('amount'),
      'vat_amount': amountController('vat_amount'),
      'charges_amount': amountController('charges_amount'),
      'discount_amount': amountController('discount_amount'),
    };
  }

  _PurchaseRowDraft _newPurchaseRow([Map<String, dynamic>? row]) {
    String amountText(String key) {
      final value = row?[key];
      if (value is num) return _amountFormat.format(value);
      return value?.toString() ?? '';
    }

    return _PurchaseRowDraft(
      name: TextEditingController(text: row?['name']?.toString() ?? ''),
      code: TextEditingController(text: row?['code']?.toString() ?? ''),
      quantity: TextEditingController(text: row?['quantity']?.toString() ?? ''),
      unit: TextEditingController(text: row?['unit']?.toString() ?? ''),
      unitCode: TextEditingController(
        text: row?['unit_code']?.toString() ?? '',
      ),
      unitRate: TextEditingController(text: amountText('unit_rate')),
      vatAmount: TextEditingController(text: amountText('vat_amount')),
      chargesAmount: TextEditingController(text: amountText('charges_amount')),
      discountAmount: TextEditingController(
        text: amountText('discount_amount'),
      ),
      isEditing: row == null,
    );
  }

  _PurchaseReceiptDraft _newPurchaseReceipt([Map<String, dynamic>? receipt]) {
    final rows =
        (receipt?['rows'] as List?)
            ?.whereType<Map>()
            .map((row) => _newPurchaseRow(Map<String, dynamic>.from(row)))
            .toList() ??
        <_PurchaseRowDraft>[];
    if (rows.isEmpty) rows.add(_newPurchaseRow());
    return _PurchaseReceiptDraft(
      number: TextEditingController(text: receipt?['number']?.toString() ?? ''),
      date: TextEditingController(text: receipt?['date']?.toString() ?? ''),
      rows: rows,
      isExpanded: receipt == null,
    );
  }

  Map<String, dynamic> _cloneClipboardData(Map<String, dynamic> data) =>
      Map<String, dynamic>.from(
        jsonDecode(jsonEncode(data)) as Map<String, dynamic>,
      );

  void _copyToClipboard(
    String kind,
    Map<String, dynamic> payload, {
    required bool cut,
  }) {
    _clipboardKind = kind;
    _clipboardPayload = _cloneClipboardData(payload);
    _clipboardIsCut = cut;
    _showMessage(cut ? 'مورد برای انتقال آماده شد.' : 'مورد کپی شد.');
  }

  bool _canPaste(String kind) =>
      _clipboardKind == kind && _clipboardPayload != null;

  Map<String, dynamic>? _clipboardData(String kind) =>
      _canPaste(kind) ? _cloneClipboardData(_clipboardPayload!) : null;

  void _completePaste(String kind) {
    if (_clipboardKind == kind && _clipboardIsCut) {
      _clipboardKind = null;
      _clipboardPayload = null;
      _clipboardIsCut = false;
    }
  }

  Map<String, dynamic> _serviceRowClipboardData(
    Map<String, TextEditingController> row,
  ) => {
    'title': row['title']!.text,
    'amount': row['amount']!.text,
    'vat_amount': row['vat_amount']!.text,
    'charges_amount': row['charges_amount']!.text,
    'discount_amount': row['discount_amount']!.text,
  };

  Map<String, dynamic> _purchaseRowClipboardData(_PurchaseRowDraft row) => {
    'name': row.name.text,
    'code': row.code.text,
    'quantity': row.quantity.text,
    'unit': row.unit.text,
    'unit_code': row.unitCode.text,
    'unit_rate': row.unitRate.text,
    'vat_amount': row.vatAmount.text,
    'charges_amount': row.chargesAmount.text,
    'discount_amount': row.discountAmount.text,
  };

  Map<String, dynamic> _purchaseReceiptClipboardData(
    _PurchaseReceiptDraft receipt,
  ) => {
    'number': receipt.number.text,
    'date': receipt.date.text,
    'rows': receipt.rows.map(_purchaseRowClipboardData).toList(),
  };

  void _cutServiceRow(
    List<Map<String, TextEditingController>> rows,
    int index,
  ) {
    _copyToClipboard(
      'service-row',
      _serviceRowClipboardData(rows[index]),
      cut: true,
    );
    final removed = rows.removeAt(index);
    for (final controller in removed.values) {
      controller.dispose();
    }
  }

  void _cutPurchaseRow(_PurchaseReceiptDraft receipt, int index) {
    _copyToClipboard(
      'purchase-row',
      _purchaseRowClipboardData(receipt.rows[index]),
      cut: true,
    );
    receipt.rows.removeAt(index).dispose();
  }

  void _cutPurchaseReceipt(List<_PurchaseReceiptDraft> receipts, int index) {
    _copyToClipboard(
      'purchase-receipt',
      _purchaseReceiptClipboardData(receipts[index]),
      cut: true,
    );
    receipts.removeAt(index).dispose();
  }

  double _purchaseRowBase(_PurchaseRowDraft row) =>
      (parseCurrencyAmount(row.quantity.text) ?? 0) *
      (parseCurrencyAmount(row.unitRate.text) ?? 0);

  double _controllerAmount(TextEditingController controller) =>
      parseCurrencyAmount(controller.text) ?? 0;

  double _serviceRowTotal(Map<String, TextEditingController> row) =>
      WorkItemDetails.lineTotal({
        'amount': _controllerAmount(row['amount']!),
        'vat_amount': _controllerAmount(row['vat_amount']!),
        'charges_amount': _controllerAmount(row['charges_amount']!),
        'discount_amount': _controllerAmount(row['discount_amount']!),
      });

  double _purchaseRowTotal(_PurchaseRowDraft row) => WorkItemDetails.lineTotal({
    'amount': _purchaseRowBase(row),
    'vat_amount': _controllerAmount(row.vatAmount),
    'charges_amount': _controllerAmount(row.chargesAmount),
    'discount_amount': _controllerAmount(row.discountAmount),
  });

  void _updateServiceVat(Map<String, TextEditingController> row) {
    if (!_autoVatForServices) return;
    final base = _controllerAmount(row['amount']!);
    row['vat_amount']!.text = _amountFormat.format(
      (base * _serviceVatRate / 100).round(),
    );
  }

  void _updatePurchaseVat(_PurchaseRowDraft row) {
    if (!_autoVatForPurchases) return;
    final base = _purchaseRowBase(row);
    row.vatAmount.text = _amountFormat.format(
      (base * _purchaseVatRate / 100).round(),
    );
  }

  double _purchaseReceiptTotal(_PurchaseReceiptDraft receipt) => receipt.rows
      .fold<double>(0, (total, row) => total + _purchaseRowTotal(row));

  List<Map<String, dynamic>> _matchingPurchaseReceipts(
    String? detailsJson,
    String query,
  ) {
    if (query.isEmpty) return const [];
    try {
      if (WorkItemDetails.kindFromJson(detailsJson) != WorkItemKind.purchase) {
        return const [];
      }
      final normalizedQuery = normalizeDigits(query.toLowerCase());
      return WorkItemDetails.purchaseReceiptsFromJson(detailsJson)
          .where(
            (receipt) =>
                normalizeDigits(jsonEncode(receipt).toLowerCase())
                    .contains(normalizedQuery),
          )
          .map((receipt) {
            final receiptRows = receipt['rows'] as List? ?? const [];
            final hasMatchingRow = receiptRows.whereType<Map>().any(
              (row) =>
                  normalizeDigits(jsonEncode(row).toLowerCase())
                      .contains(normalizedQuery),
            );
            return {
              'receipt': receipt,
              'search_query': hasMatchingRow ? query : '',
            };
          })
          .toList();
    } on FormatException {
      return const [];
    }
  }

  WorkItemKind _workItemKind(String? detailsJson) {
    try {
      return WorkItemDetails.kindFromJson(detailsJson);
    } on FormatException {
      return WorkItemKind.service;
    }
  }

  String? _optionalMoneyError(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final amount = parseCurrencyAmount(value);
    return amount == null || amount < 0
        ? 'مبلغ معتبر و نامنفی وارد کنید.'
        : null;
  }

  String? _purchaseRowError(_PurchaseRowDraft row) {
    if (row.name.text.trim().isEmpty) return 'نام و مشخصات جنس الزامی است.';
    if ((parseCurrencyAmount(row.quantity.text) ?? 0) <= 0) {
      return 'مقدار دریافتی باید بیشتر از صفر باشد.';
    }
    if (row.unit.text.trim().isEmpty) return 'واحد جنس الزامی است.';
    if ((parseCurrencyAmount(row.unitRate.text) ?? 0) <= 0) {
      return 'نرخ واحد باید بیشتر از صفر باشد.';
    }
    if (_optionalMoneyError(row.vatAmount.text) != null ||
        _optionalMoneyError(row.chargesAmount.text) != null ||
        _optionalMoneyError(row.discountAmount.text) != null) {
      return 'مالیات، عوارض و تخفیف باید مبلغ معتبر و نامنفی باشند.';
    }
    if (_purchaseRowTotal(row) <= 0) {
      return 'جمع ردیف پس از کسر تخفیف باید بیشتر از صفر باشد.';
    }
    return null;
  }

  Future<void> _showCreateDialog({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    if (!isEdit && _persons.isEmpty) {
      _showMessage('ابتدا از بخش «اشخاص و حساب‌ها» یک ذینفع تعریف کنید.');
      return;
    }
    if (!isEdit && _fiscalYears.isEmpty) {
      _showMessage('ابتدا از بخش «تعاریف پایه» یک سال مالی تعریف کنید.');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(
      text: existing?['title']?.toString() ?? '',
    );
    final descriptionController = TextEditingController(
      text: existing?['description']?.toString() ?? '',
    );
    final dialogWidth = math
        .min(MediaQuery.sizeOf(context).width * 0.94, 1100.0)
        .toDouble();
    final detailRows = <Map<String, TextEditingController>>[];
    final receipts = <_PurchaseReceiptDraft>[];
    var kind = WorkItemKind.service;
    try {
      final raw = existing?['details_json']?.toString();
      kind = WorkItemDetails.kindFromJson(raw);
      if (kind == WorkItemKind.purchase) {
        receipts.addAll(
          WorkItemDetails.purchaseReceiptsFromJson(raw)
              .map(_newPurchaseReceipt),
        );
      } else {
        detailRows.addAll(
          WorkItemDetails.serviceRowsFromJson(raw).map(_newServiceRow),
        );
      }
    } catch (error) {
      titleController.dispose();
      descriptionController.dispose();
      _showMessage(
        'خواندن جزئیات خدمات/خرید ناموفق بود: $error',
        isError: true,
      );
      return;
    }
    if (detailRows.isEmpty) detailRows.add(_newServiceRow());
    if (receipts.isEmpty) receipts.add(_newPurchaseReceipt());
    int? personId = existing?['person_id'] as int?;
    int? fiscalYearId = isEdit
        ? existing['fiscal_year_id'] as int?
        : _defaultFiscalYearId;
    int? unitSignerId =
        isEdit &&
            _unitSigners.any(
              (signer) => signer['id'] == existing['unit_signer_id'],
            )
        ? existing['unit_signer_id'] as int?
        : null;
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              isEdit ? 'ویرایش خدمات یا خرید' : 'تعریف خدمات یا خرید',
            ),
            content: SizedBox(
              width: dialogWidth,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isEdit)
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'شخص حقیقی/حقوقی',
                            border: OutlineInputBorder(),
                          ),
                          child: Text(existing['person_name'].toString()),
                        )
                      else
                        SearchableDropdownFormField<int>(
                          labelText: 'شخص حقیقی/حقوقی',
                          value: personId,
                          options: _persons
                              .map(
                                (person) => SearchableDropdownOption<int>(
                                  value: person['id'] as int,
                                  title: person['full_name'].toString(),
                                  subtitle: person['national_id']?.toString(),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setDialogState(() => personId = value),
                          validator: (value) => value == null ? 'الزامی' : null,
                        ),
                      const SizedBox(height: 12),
                      SearchableDropdownFormField<int>(
                        labelText: 'سال مالی',
                        value: fiscalYearId,
                        options: _fiscalYears
                            .map(
                              (year) => SearchableDropdownOption<int>(
                                value: year['id'] as int,
                                title: year['title'].toString(),
                                subtitle: year['is_active'] == 1
                                    ? 'سال مالی فعال'
                                    : null,
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setDialogState(() => fiscalYearId = value),
                        validator: (value) => value == null ? 'الزامی' : null,
                      ),
                      const SizedBox(height: 12),
                      SearchableDropdownFormField<int>(
                        labelText: 'واحد بهره‌بردار',
                        value: unitSignerId,
                        options: _unitSigners
                            .map(
                              (signer) => SearchableDropdownOption<int>(
                                value: signer['id'] as int,
                                title: signer['unit'].toString(),
                                subtitle: signer['full_name'].toString(),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setDialogState(() => unitSignerId = value),
                        validator: (value) => value == null
                            ? 'واحد بهره‌بردار الزامی است.'
                            : null,
                      ),
                      if (_unitSigners.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'ابتدا در تنظیمات ← امضاکنندگان، مدیر و واحد بهره‌بردار را تعریف کنید.',
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      SegmentedButton<WorkItemKind>(
                        segments: const [
                          ButtonSegment(
                            value: WorkItemKind.service,
                            icon: Icon(Icons.design_services_outlined),
                            label: Text('خدمات'),
                          ),
                          ButtonSegment(
                            value: WorkItemKind.purchase,
                            icon: Icon(Icons.inventory_2_outlined),
                            label: Text('خرید'),
                          ),
                        ],
                        selected: {kind},
                        onSelectionChanged: (selection) =>
                            setDialogState(() => kind = selection.first),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'عنوان خدمات/خرید',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'عنوان را وارد کنید.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descriptionController,
                        minLines: 1,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'توضیحات خدمات/خرید',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (kind == WorkItemKind.service) ...[
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            'جزئیات و قیمت‌ها',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        for (
                          var index = 0;
                          index < detailRows.length;
                          index++
                        ) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'ردیف ${index + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'کپی ردیف',
                                onPressed: () => setDialogState(
                                  () => _copyToClipboard(
                                    'service-row',
                                    _serviceRowClipboardData(detailRows[index]),
                                    cut: false,
                                  ),
                                ),
                                icon: const Icon(Icons.copy),
                              ),
                              IconButton(
                                tooltip: detailRows.length == 1
                                    ? 'حداقل یک ردیف باید باقی بماند'
                                    : 'قیچی ردیف',
                                onPressed: detailRows.length == 1
                                    ? null
                                    : () => setDialogState(
                                        () => _cutServiceRow(detailRows, index),
                                      ),
                                icon: const Icon(Icons.content_cut),
                              ),
                              IconButton(
                                tooltip: 'حذف جزئیات',
                                onPressed: detailRows.length == 1
                                    ? null
                                    : () => setDialogState(() {
                                        final removed = detailRows.removeAt(
                                          index,
                                        );
                                        for (final controller
                                            in removed.values) {
                                          controller.dispose();
                                        }
                                      }),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: detailRows[index]['title'],
                                  decoration: InputDecoration(
                                    labelText: 'شرح جزئیات ${index + 1}',
                                    border: const OutlineInputBorder(),
                                  ),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? 'شرح الزامی است.'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: detailRows[index]['amount'],
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setDialogState(() {
                                    _updateServiceVat(detailRows[index]);
                                  }),
                                  inputFormatters: const [
                                    ThousandsSeparatorInputFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'مبلغ پایه (ریال)',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    final amount = parseCurrencyAmount(
                                      value ?? '',
                                    );
                                    return amount == null || amount <= 0
                                        ? 'نامعتبر'
                                        : null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final entry in [
                                ('vat_amount', 'مالیات بر ارزش افزوده (ریال)'),
                                ('charges_amount', 'عوارض (ریال)'),
                                ('discount_amount', 'تخفیف (ریال)'),
                              ])
                                SizedBox(
                                  width: 170,
                                  child: TextFormField(
                                    controller: detailRows[index][entry.$1],
                                    keyboardType: TextInputType.number,
                                    inputFormatters: const [
                                      ThousandsSeparatorInputFormatter(),
                                    ],
                                    onChanged: (_) => setDialogState(() {}),
                                    decoration: InputDecoration(
                                      labelText: entry.$2,
                                      border: const OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    validator: _optionalMoneyError,
                                  ),
                                ),
                            ],
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              'جمع ردیف: ${_amountFormat.format(_serviceRowTotal(detailRows[index]))} ریال',
                            ),
                          ),
                        ],
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () => setDialogState(
                                () => detailRows.add(_newServiceRow()),
                              ),
                              icon: const Icon(Icons.add),
                              label: const Text('افزودن جزئیات'),
                            ),
                            TextButton.icon(
                              onPressed: _canPaste('service-row')
                                  ? () => setDialogState(() {
                                      final data = _clipboardData(
                                        'service-row',
                                      );
                                      if (data == null) return;
                                      detailRows.add(_newServiceRow(data));
                                      _completePaste('service-row');
                                    })
                                  : null,
                              icon: const Icon(Icons.content_paste),
                              label: const Text('چسباندن ردیف'),
                            ),
                          ],
                        ),
                        Builder(
                          builder: (_) {
                            final total = detailRows.fold<double>(
                              0,
                              (sum, row) => sum + _serviceRowTotal(row),
                            );
                            return Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                'مبلغ کل از جمع جزئیات: ${_amountFormat.format(total)} ریال',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ] else ...[
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            'قبض‌های انبار',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        for (
                          var receiptIndex = 0;
                          receiptIndex < receipts.length;
                          receiptIndex++
                        )
                          _buildReceiptEditor(
                            receipts,
                            receiptIndex,
                            setDialogState,
                          ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () => setDialogState(() {
                                for (final receipt in receipts) {
                                  receipt.isExpanded = false;
                                }
                                receipts.add(_newPurchaseReceipt());
                              }),
                              icon: const Icon(Icons.add),
                              label: const Text('افزودن قبض انبار'),
                            ),
                            TextButton.icon(
                              onPressed: _canPaste('purchase-receipt')
                                  ? () => setDialogState(() {
                                      final data = _clipboardData(
                                        'purchase-receipt',
                                      );
                                      if (data == null) return;
                                      for (final receipt in receipts) {
                                        receipt.isExpanded = false;
                                      }
                                      receipts.add(_newPurchaseReceipt(data));
                                      _completePaste('purchase-receipt');
                                    })
                                  : null,
                              icon: const Icon(Icons.content_paste),
                              label: const Text('چسباندن قبض'),
                            ),
                          ],
                        ),
                        Builder(
                          builder: (_) {
                            final total = receipts.fold<double>(
                              0,
                              (sum, receipt) =>
                                  sum + _purchaseReceiptTotal(receipt),
                            );
                            return Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                'مبلغ کل خرید: ${_amountFormat.format(total)} ریال',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton.icon(
                onPressed: saving
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        if (kind == WorkItemKind.service) {
                          for (
                            var index = 0;
                            index < detailRows.length;
                            index++
                          ) {
                            if (_serviceRowTotal(detailRows[index]) <= 0) {
                              _showMessage(
                                'جمع ردیف خدمات ${index + 1} پس از کسر تخفیف باید بیشتر از صفر باشد.',
                                isError: true,
                              );
                              return;
                            }
                          }
                        }
                        if (kind == WorkItemKind.purchase) {
                          for (
                            var receiptIndex = 0;
                            receiptIndex < receipts.length;
                            receiptIndex++
                          ) {
                            final receipt = receipts[receiptIndex];
                            if (receipt.number.text.trim().isEmpty ||
                                receipt.date.text.trim().isEmpty) {
                              setDialogState(() {
                                for (final otherReceipt in receipts) {
                                  otherReceipt.isExpanded = false;
                                }
                                receipt.isExpanded = true;
                              });
                              _showMessage(
                                'قبض ${receiptIndex + 1}: شماره و تاریخ قبض الزامی است.',
                                isError: true,
                              );
                              return;
                            }
                            for (
                              var rowIndex = 0;
                              rowIndex < receipt.rows.length;
                              rowIndex++
                            ) {
                              final row = receipt.rows[rowIndex];
                              final rowError = _purchaseRowError(row);
                              if (rowError != null) {
                                setDialogState(() {
                                  for (final otherReceipt in receipts) {
                                    for (final otherRow in otherReceipt.rows) {
                                      otherRow.isEditing = false;
                                    }
                                  }
                                  receipt.isExpanded = true;
                                  row.isEditing = true;
                                });
                                _showMessage(
                                  'قبض ${receiptIndex + 1}، ردیف '
                                  '${rowIndex + 1}: $rowError',
                                  isError: true,
                                );
                                return;
                              }
                            }
                          }
                        }
                        setDialogState(() => saving = true);
                        try {
                          final service = DatabaseService.instance;
                          late final String detailsJson;
                          late final double totalAmount;
                          if (kind == WorkItemKind.service) {
                            final details = detailRows
                                .map(
                                  (row) => <String, dynamic>{
                                    'title': row['title']!.text.trim(),
                                    'amount':
                                        parseCurrencyAmount(
                                          row['amount']!.text,
                                        ) ??
                                        0,
                                    'vat_amount': _controllerAmount(
                                      row['vat_amount']!,
                                    ),
                                    'charges_amount': _controllerAmount(
                                      row['charges_amount']!,
                                    ),
                                    'discount_amount': _controllerAmount(
                                      row['discount_amount']!,
                                    ),
                                  },
                                )
                                .toList();
                            totalAmount = details.fold<double>(
                              0,
                              (sum, item) =>
                                  sum + WorkItemDetails.lineTotal(item),
                            );
                            detailsJson = jsonEncode(details);
                          } else {
                            final receiptDetails = receipts
                                .map(
                                  (receipt) => {
                                    'number': receipt.number.text.trim(),
                                    'date': receipt.date.text.trim(),
                                    'rows': [
                                      for (
                                        var rowIndex = 0;
                                        rowIndex < receipt.rows.length;
                                        rowIndex++
                                      )
                                        {
                                          'row_number': rowIndex + 1,
                                          'name': receipt
                                              .rows[rowIndex]
                                              .name
                                              .text
                                              .trim(),
                                          'code': receipt
                                              .rows[rowIndex]
                                              .code
                                              .text
                                              .trim(),
                                          'quantity': parseCurrencyAmount(
                                            receipt
                                                .rows[rowIndex]
                                                .quantity
                                                .text,
                                          ),
                                          'unit': receipt
                                              .rows[rowIndex]
                                              .unit
                                              .text
                                              .trim(),
                                          'unit_code': receipt
                                              .rows[rowIndex]
                                              .unitCode
                                              .text
                                              .trim(),
                                          'unit_rate': parseCurrencyAmount(
                                            receipt
                                                .rows[rowIndex]
                                                .unitRate
                                                .text,
                                          ),
                                          'amount': _purchaseRowBase(
                                            receipt.rows[rowIndex],
                                          ),
                                          'vat_amount': _controllerAmount(
                                            receipt.rows[rowIndex].vatAmount,
                                          ),
                                          'charges_amount': _controllerAmount(
                                            receipt
                                                .rows[rowIndex]
                                                .chargesAmount,
                                          ),
                                          'discount_amount': _controllerAmount(
                                            receipt
                                                .rows[rowIndex]
                                                .discountAmount,
                                          ),
                                        },
                                    ],
                                  },
                                )
                                .toList();
                            totalAmount = receipts.fold<double>(
                              0,
                              (sum, receipt) =>
                                  sum + _purchaseReceiptTotal(receipt),
                            );
                            detailsJson = WorkItemDetails.encodePurchase(
                              receiptDetails,
                            );
                          }
                          if (totalAmount <= 0) {
                            throw StateError(
                              'مبلغ کل باید بزرگ‌تر از صفر باشد.',
                            );
                          }
                          if (isEdit) {
                            await service.updateWorkItem(
                              workItemId: existing['work_item_id'] as int,
                              fiscalYearId: fiscalYearId!,
                              unitSignerId: unitSignerId!,
                              title: titleController.text,
                              description: descriptionController.text,
                              totalAmount: totalAmount,
                              detailsJson: detailsJson,
                            );
                          } else {
                            await service.insertWorkItem(
                              personId: personId!,
                              fiscalYearId: fiscalYearId!,
                              unitSignerId: unitSignerId!,
                              title: titleController.text,
                              description: descriptionController.text,
                              totalAmount: totalAmount,
                              detailsJson: detailsJson,
                            );
                          }
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                          await _loadData();
                          _showMessage(
                            isEdit
                                ? 'خدمات/خرید با موفقیت ویرایش شد.'
                                : 'خدمات/خرید با موفقیت ثبت شد.',
                          );
                        } catch (error) {
                          setDialogState(() => saving = false);
                          _showMessage(
                            'ذخیره خدمات/خرید ناموفق بود: $error',
                            isError: true,
                          );
                        }
                      },
                icon: const Icon(Icons.save_outlined),
                label: Text(isEdit ? 'ذخیره تغییرات' : 'ثبت'),
              ),
            ],
          ),
        ),
      ),
    );

    titleController.dispose();
    descriptionController.dispose();
    for (final row in detailRows) {
      row['title']?.dispose();
      row['amount']?.dispose();
    }
    for (final receipt in receipts) {
      receipt.dispose();
    }
  }

  Widget _buildReceiptEditor(
    List<_PurchaseReceiptDraft> receipts,
    int receiptIndex,
    StateSetter setDialogState,
  ) {
    final receipt = receipts[receiptIndex];
    final total = _amountFormat.format(_purchaseReceiptTotal(receipt));
    void toggleReceipt() => setDialogState(() {
      final shouldExpand = !receipt.isExpanded;
      for (final otherReceipt in receipts) {
        otherReceipt.isExpanded = false;
      }
      receipt.isExpanded = shouldExpand;
    });
    String? requiredValue(String? value) =>
        value == null || value.trim().isEmpty ? 'الزامی' : null;

    return AlternatingBorderCard(
      color: _alternatingPurchaseColor(context, receiptIndex),
      borderColor: alternatingBorderColor(context, receiptIndex),
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: toggleReceipt,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'قبض انبار ${receiptIndex + 1}'
                            ' | شماره: ${receipt.number.text.isEmpty ? 'ثبت‌نشده' : receipt.number.text}'
                            ' | تاریخ: ${receipt.date.text.isEmpty ? 'ثبت‌نشده' : receipt.date.text}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'جمع کل: $total ریال',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: receipt.isExpanded ? 'جمع‌کردن قبض' : 'بازکردن قبض',
                  onPressed: toggleReceipt,
                  icon: Icon(
                    receipt.isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                ),
                IconButton(
                  tooltip: 'مشاهده خلاصه قبض',
                  onPressed: () => showPurchaseReceiptSummaryDialog(context, {
                    'number': receipt.number.text,
                    'date': receipt.date.text,
                    'rows': receipt.rows
                        .map(
                          (row) => {
                            ..._purchaseRowClipboardData(row),
                            'amount': _purchaseRowBase(row),
                          },
                        )
                        .toList(),
                  }, title: 'خلاصه قبض انبار ${receiptIndex + 1}'),
                  icon: const Icon(Icons.table_view_outlined),
                ),
                IconButton(
                  tooltip: 'کپی قبض انبار',
                  onPressed: () => setDialogState(
                    () => _copyToClipboard(
                      'purchase-receipt',
                      _purchaseReceiptClipboardData(receipt),
                      cut: false,
                    ),
                  ),
                  icon: const Icon(Icons.copy),
                ),
                IconButton(
                  tooltip: receipts.length == 1
                      ? 'حداقل یک قبض باید باقی بماند'
                      : 'قیچی قبض انبار',
                  onPressed: receipts.length == 1
                      ? null
                      : () => setDialogState(
                          () => _cutPurchaseReceipt(receipts, receiptIndex),
                        ),
                  icon: const Icon(Icons.content_cut),
                ),
                if (receipts.length > 1)
                  IconButton(
                    tooltip: 'حذف قبض انبار',
                    onPressed: () => setDialogState(() {
                      receipts.removeAt(receiptIndex).dispose();
                    }),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            if (receipt.isExpanded) ...[
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: receipt.number,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'شماره قبض',
                        border: OutlineInputBorder(),
                      ),
                      validator: requiredValue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: receipt.date,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'تاریخ قبض',
                        hintText: '۱۴۰۵/۰۱/۰۱',
                        border: OutlineInputBorder(),
                      ),
                      validator: requiredValue,
                    ),
                  ),
                ],
              ),
              for (var index = 0; index < receipt.rows.length; index++)
                _buildPurchaseRowEditor(
                  receipt,
                  index,
                  setDialogState,
                  requiredValue,
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => setDialogState(() {
                        for (final row in receipt.rows) {
                          row.isEditing = false;
                        }
                        receipt.rows.add(_newPurchaseRow());
                      }),
                      icon: const Icon(Icons.add),
                      label: const Text('افزودن ردیف قبض'),
                    ),
                    TextButton.icon(
                      onPressed: _canPaste('purchase-row')
                          ? () => setDialogState(() {
                              final data = _clipboardData('purchase-row');
                              if (data == null) return;
                              for (final row in receipt.rows) {
                                row.isEditing = false;
                              }
                              final pastedRow = _newPurchaseRow(data)
                                ..isEditing = true;
                              receipt.rows.add(pastedRow);
                              _completePaste('purchase-row');
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (pastedRow.nameFocusNode.canRequestFocus) {
                                  pastedRow.nameFocusNode.requestFocus();
                                }
                              });
                            })
                          : null,
                      icon: const Icon(Icons.content_paste),
                      label: const Text('چسباندن ردیف'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _alternatingPurchaseColor(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    return index.isEven
        ? colors.surfaceContainerLow
        : colors.surfaceContainerHighest;
  }

  Widget _buildPurchaseRowEditor(
    _PurchaseReceiptDraft receipt,
    int index,
    StateSetter setDialogState,
    String? Function(String?) requiredValue,
  ) {
    final row = receipt.rows[index];
    String? positiveNumber(String? value) {
      final amount = parseCurrencyAmount(value ?? '');
      return amount == null || amount <= 0
          ? 'مقدار باید بیشتر از صفر باشد.'
          : null;
    }

    Widget field(
      TextEditingController controller,
      String label, {
      String? Function(String?)? validator,
      bool numeric = false,
      bool decimal = false,
      FocusNode? focusNode,
      void Function(String)? onChanged,
    }) {
      return TextFormField(
        controller: controller,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(decimal: decimal)
            : TextInputType.text,
        focusNode: focusNode,
        inputFormatters: numeric && !decimal
            ? const [ThousandsSeparatorInputFormatter()]
            : null,
        onChanged: numeric || onChanged != null
            ? (value) {
                onChanged?.call(value);
                setDialogState(() {});
              }
            : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: validator,
      );
    }

    return AlternatingBorderCard(
      color: _alternatingPurchaseColor(context, index),
      borderColor: alternatingBorderColor(context, index),
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'ردیف ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'انتقال به بالا',
                  onPressed: index == 0
                      ? null
                      : () => setDialogState(() {
                          receipt.rows.insert(
                            index - 1,
                            receipt.rows.removeAt(index),
                          );
                        }),
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: 'انتقال به پایین',
                  onPressed: index == receipt.rows.length - 1
                      ? null
                      : () => setDialogState(() {
                          receipt.rows.insert(
                            index + 1,
                            receipt.rows.removeAt(index),
                          );
                        }),
                  icon: const Icon(Icons.arrow_downward),
                ),
                IconButton(
                  tooltip: 'کپی ردیف',
                  onPressed: () => setDialogState(
                    () => _copyToClipboard(
                      'purchase-row',
                      _purchaseRowClipboardData(row),
                      cut: false,
                    ),
                  ),
                  icon: const Icon(Icons.copy),
                ),
                IconButton(
                  tooltip: receipt.rows.length == 1
                      ? 'حداقل یک ردیف باید در قبض باقی بماند'
                      : 'قیچی ردیف',
                  onPressed: receipt.rows.length == 1
                      ? null
                      : () => setDialogState(
                          () => _cutPurchaseRow(receipt, index),
                        ),
                  icon: const Icon(Icons.content_cut),
                ),
                IconButton(
                  tooltip: row.isEditing ? 'پایان ویرایش' : 'ویرایش ردیف',
                  onPressed: () =>
                      setDialogState(() => row.isEditing = !row.isEditing),
                  icon: Icon(
                    row.isEditing ? Icons.check_circle_outline : Icons.edit,
                  ),
                ),
                IconButton(
                  tooltip: 'حذف ردیف',
                  onPressed: receipt.rows.length == 1
                      ? null
                      : () => setDialogState(() {
                          receipt.rows.removeAt(index).dispose();
                        }),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (!row.isEditing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '${row.name.text.trim().isEmpty ? 'مشخصات وارد نشده' : row.name.text.trim()}'
                  '${row.code.text.trim().isEmpty ? '' : ' (${row.code.text.trim()})'}\n'
                  'مقدار: ${row.quantity.text} ${row.unit.text}'
                  ' | نرخ: ${row.unitRate.text} ریال'
                  ' | پایه: ${_amountFormat.format(_purchaseRowBase(row))} ریال'
                  ' | مالیات: ${_amountFormat.format(_controllerAmount(row.vatAmount))}'
                  ' | عوارض: ${_amountFormat.format(_controllerAmount(row.chargesAmount))}'
                  ' | تخفیف: ${_amountFormat.format(_controllerAmount(row.discountAmount))}'
                  ' | جمع: ${_amountFormat.format(_purchaseRowTotal(row))} ریال',
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: field(
                      row.name,
                      'نام و مشخصات جنس',
                      validator: requiredValue,
                      focusNode: row.nameFocusNode,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: field(row.code, 'کد جنس')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: field(
                      row.quantity,
                      'مقدار دریافتی',
                      validator: positiveNumber,
                      numeric: true,
                      decimal: true,
                      onChanged: (_) => _updatePurchaseVat(row),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: field(
                      row.unit,
                      'واحد جنس',
                      validator: requiredValue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: field(row.unitCode, 'کد واحد جنس')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: field(
                      row.unitRate,
                      'نرخ واحد (ریال)',
                      validator: positiveNumber,
                      numeric: true,
                      onChanged: (_) => _updatePurchaseVat(row),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'مبلغ پایه ردیف (ریال)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: Text(_amountFormat.format(_purchaseRowBase(row))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 170,
                    child: field(
                      row.vatAmount,
                      'مالیات بر ارزش افزوده (ریال)',
                      numeric: true,
                      validator: _optionalMoneyError,
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: field(
                      row.chargesAmount,
                      'عوارض (ریال)',
                      numeric: true,
                      validator: _optionalMoneyError,
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: field(
                      row.discountAmount,
                      'تخفیف (ریال)',
                      numeric: true,
                      validator: _optionalMoneyError,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'جمع ردیف: ${_amountFormat.format(_purchaseRowTotal(row))} ریال',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _detailAmount(dynamic value) {
    if (value is num) return value.toDouble();
    return parseCurrencyAmount(value?.toString() ?? '') ?? 0;
  }

  double _purchaseDetailBase(Map<String, dynamic> row) {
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
      _purchaseDetailBase(row) +
      _detailAmount(row['vat_amount']) +
      _detailAmount(row['charges_amount']) -
      _detailAmount(row['discount_amount']);

  Widget _workItemDetailTable(
    BuildContext context, {
    required List<List<String>> rows,
    required Map<int, TableColumnWidth> columnWidths,
    bool headerOnly = false,
    Set<int> highlightedRows = const {},
  }) {
    final colors = Theme.of(context).colorScheme;
    final headers = rows.first;
    final dataRows = rows.skip(1).toList();
    final displayRows = headerOnly ? [headers] : dataRows;
    return Table(
      columnWidths: columnWidths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: colors.outlineVariant),
        bottom: BorderSide(color: colors.outlineVariant),
      ),
      children: [
        for (var index = 0; index < displayRows.length; index++)
          TableRow(
            decoration: BoxDecoration(
              color: headerOnly
                  ? colors.surfaceContainerHighest
                  : highlightedRows.contains(index)
                  ? colors.tertiaryContainer
                  : index.isEven
                  ? colors.surfaceContainerLow
                  : colors.surface,
            ),
            children: [
              for (final value in displayRows[index])
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    value,
                    softWrap: true,
                    textAlign: TextAlign.right,
                    style: headerOnly
                        ? Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontWeight: FontWeight.bold)
                        : Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _showWorkItemDetails(
    Map<String, dynamic> item, {
    String searchQuery = '',
  }) async {
    final paid = _detailAmount(item['paid_amount']);
    final total = _detailAmount(item['total_amount']);
    final remaining = _detailAmount(item['remaining_amount']);
    final detailsJson = item['details_json']?.toString();
    final kind = _workItemKind(detailsJson);
    List<Map<String, dynamic>> serviceRows = [];
    List<Map<String, dynamic>> purchaseReceipts = [];
    String? detailsError;
    try {
      if (kind == WorkItemKind.purchase) {
        purchaseReceipts = WorkItemDetails.purchaseReceiptsFromJson(
          detailsJson,
        );
      } else {
        serviceRows = WorkItemDetails.serviceRowsFromJson(detailsJson);
      }
    } on FormatException {
      detailsError = 'قالب جزئیات ذخیره‌شده قابل خواندن نیست.';
    }
    if (detailsError == null && kind == WorkItemKind.purchase) {
      await _showPurchaseWorkItemDetails(
        item,
        purchaseReceipts,
        paid: paid,
        total: total,
        remaining: remaining,
        searchQuery: searchQuery,
      );
      return;
    }

    final List<String> headers;
    final List<List<String>> tableRows;
    final Map<int, TableColumnWidth> columnWidths;
    final double detailsTotal;
    if (detailsError != null) {
      headers = const ['خطا'];
      tableRows = [
        [detailsError],
      ];
      columnWidths = const {0: FlexColumnWidth(1)};
      detailsTotal = 0;
    } else if (kind == WorkItemKind.service) {
      headers = const [
        'ردیف خدمات',
        'جزئیات مبالغ (ریال)',
        'جمع کل ردیف (ریال)',
      ];
      tableRows = [
        for (var index = 0; index < serviceRows.length; index++)
          [
            '${index + 1}. ${serviceRows[index]['title'] ?? ''}',
            [
              'مبلغ پایه: ${_amountFormat.format(_detailAmount(serviceRows[index]['amount']))}',
              'مالیات: ${_amountFormat.format(_detailAmount(serviceRows[index]['vat_amount']))}',
              'عوارض: ${_amountFormat.format(_detailAmount(serviceRows[index]['charges_amount']))}',
              'تخفیف: ${_amountFormat.format(_detailAmount(serviceRows[index]['discount_amount']))}',
            ].join('\n'),
            _amountFormat.format(_detailRowTotal(serviceRows[index])),
          ],
      ];
      columnWidths = const {
        0: FlexColumnWidth(1.3),
        1: FlexColumnWidth(1.8),
        2: FlexColumnWidth(0.9),
      };
      detailsTotal = serviceRows.fold<double>(
        0,
        (sum, row) => sum + _detailRowTotal(row),
      );
    } else {
      headers = const ['ریز جزئیات'];
      tableRows = const [];
      columnWidths = const {0: FlexColumnWidth(1)};
      detailsTotal = 0;
    }

    final screenSize = MediaQuery.sizeOf(context);
    final table = [headers, ...tableRows];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(item['title'].toString()),
          content: SizedBox(
            width: math.min(screenSize.width * 0.9, 1100.0).toDouble(),
            height: math.min(screenSize.height * 0.68, 600.0).toDouble(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text(
                          'نوع: ${kind == WorkItemKind.purchase ? 'خرید' : 'خدمات'}',
                        ),
                        Text('سال مالی: ${item['fiscal_year_title'] ?? '—'}'),
                        Text('واحد: ${item['operating_unit'] ?? '—'}'),
                        Text('مدیر: ${item['unit_manager_name'] ?? '—'}'),
                        Text('ذینفع: ${item['person_name'] ?? '—'}'),
                        Text(
                          'کل: ${_amountFormat.format(total)} ریال',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('پرداخت‌شده: ${_amountFormat.format(paid)} ریال'),
                        Text('مانده: ${_amountFormat.format(remaining)} ریال'),
                      ],
                    ),
                  ),
                ),
                if ((item['description']?.toString().trim() ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('توضیحات: ${item['description']}'),
                  ),
                const SizedBox(height: 4),
                if (tableRows.isEmpty && detailsError == null)
                  const Expanded(
                    child: Center(
                      child: Text('ریز جزئیاتی برای نمایش وجود ندارد.'),
                    ),
                  )
                else ...[
                  _workItemDetailTable(
                    dialogContext,
                    rows: [headers],
                    columnWidths: columnWidths,
                    headerOnly: true,
                  ),
                  Expanded(
                    child: detailsError != null
                        ? SingleChildScrollView(
                            child: _workItemDetailTable(
                              dialogContext,
                              rows: table,
                              columnWidths: columnWidths,
                            ),
                          )
                        : tableRows.isEmpty
                        ? const Center(
                            child: Text('ریز جزئیاتی برای نمایش وجود ندارد.'),
                          )
                        : SingleChildScrollView(
                            child: _workItemDetailTable(
                              dialogContext,
                              rows: table,
                              columnWidths: columnWidths,
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'جمع کل جزئیات: ${_amountFormat.format(detailsTotal)} ریال',
                        style: Theme.of(dialogContext).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPurchaseWorkItemDetails(
    Map<String, dynamic> item,
    List<Map<String, dynamic>> receipts, {
    required double paid,
    required double total,
    required double remaining,
    required String searchQuery,
  }) async {
    if (receipts.isEmpty) {
      _showMessage('برای این خرید قبضی ثبت نشده است.');
      return;
    }

    final normalizedQuery = normalizeDigits(searchQuery.trim().toLowerCase());
    var selectedReceiptIndex = 0;
    var initialSearchQuery = '';
    if (normalizedQuery.isNotEmpty) {
      for (var index = 0; index < receipts.length; index++) {
        final rows = (receipts[index]['rows'] as List? ?? const [])
            .whereType<Map>();
        final hasMatchingRow = rows.any(
          (row) => normalizeDigits(jsonEncode(row).toLowerCase()).contains(
            normalizedQuery,
          ),
        );
        if (hasMatchingRow) {
          selectedReceiptIndex = index;
          initialSearchQuery = searchQuery;
          break;
        }
      }
    }

    final searchController = TextEditingController(text: initialSearchQuery);
    final screenSize = MediaQuery.sizeOf(context);
    const tableHeaders = [
      'ردیف',
      'نام و کد جنس',
      'مقدار و واحد',
      'جزئیات مبالغ (ریال)',
      'جمع کل ردیف (ریال)',
    ];
    const columnWidths = {
      0: FlexColumnWidth(0.4),
      1: FlexColumnWidth(1.2),
      2: FlexColumnWidth(1.0),
      3: FlexColumnWidth(1.6),
      4: FlexColumnWidth(1.0),
    };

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
              final normalizedSearch = normalizeDigits(
                searchController.text.trim().toLowerCase(),
              );
              final visibleRows = <Map<String, dynamic>>[];
              for (final row in allRows) {
                final searchable = normalizeDigits(jsonEncode(row).toLowerCase());
                if (normalizedSearch.isEmpty ||
                    searchable.contains(normalizedSearch)) {
                  visibleRows.add(row);
                }
              }
              final itemRows = [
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
                      'مبلغ پایه: ${_amountFormat.format(_purchaseDetailBase(visibleRows[index]))}',
                      'مالیات: ${_amountFormat.format(_detailAmount(visibleRows[index]['vat_amount']))}',
                      'عوارض: ${_amountFormat.format(_detailAmount(visibleRows[index]['charges_amount']))}',
                      'تخفیف: ${_amountFormat.format(_detailAmount(visibleRows[index]['discount_amount']))}',
                    ].join('\n'),
                    _amountFormat.format(
                      _purchaseDetailRowTotal(visibleRows[index]),
                    ),
                  ],
              ];
              final receiptTotal = allRows.fold<double>(
                0,
                (sum, row) => sum + _purchaseDetailRowTotal(row),
              );
              final receiptList = ListView.builder(
                itemCount: receipts.length,
                itemBuilder: (context, index) {
                  final receipt = receipts[index];
                  final number = receipt['number']?.toString().trim();
                  final date = receipt['date']?.toString().trim();
                  return ListTile(
                    dense: true,
                    selected: index == selectedReceiptIndex,
                    title: Text(
                      'قبض ${index + 1} | ${number?.isNotEmpty == true ? number : 'بدون شماره'}',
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
              final receiptDetails = Column(
                children: [
                  Text(
                    'شماره قبض: ${selectedReceipt['number']?.toString().trim().isNotEmpty == true ? selectedReceipt['number'] : '—'}'
                    ' | تاریخ: ${selectedReceipt['date']?.toString().trim().isNotEmpty == true ? selectedReceipt['date'] : '—'}',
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
                  _workItemDetailTable(
                    context,
                    rows: [tableHeaders],
                    columnWidths: columnWidths,
                    headerOnly: true,
                  ),
                  Expanded(
                    child: visibleRows.isEmpty
                        ? const Center(
                            child: Text('قلمی با عبارت جستجو‌شده پیدا نشد.'),
                          )
                        : SingleChildScrollView(
                            child: _workItemDetailTable(
                              context,
                              rows: [tableHeaders, ...itemRows],
                              columnWidths: columnWidths,
                              highlightedRows: normalizedSearch.isEmpty
                                  ? const {}
                                  : {
                                      for (var index = 0;
                                          index < itemRows.length;
                                          index++)
                                        index,
                                    },
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'جمع کل قبض: ${_amountFormat.format(receiptTotal)} ریال',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              );

              return AlertDialog(
                title: Text('جزئیات خرید: ${item['title']}'),
                content: SizedBox(
                  width: math.min(screenSize.width * 0.92, 1200.0).toDouble(),
                  height: math.min(screenSize.height * 0.68, 600.0).toDouble(),
                  child: Column(
                    children: [
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 4,
                            children: [
                              Text('ذینفع: ${item['person_name'] ?? '—'}'),
                              Text('واحد: ${item['operating_unit'] ?? '—'}'),
                              Text(
                                'کل: ${_amountFormat.format(total)} ریال',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'پرداخت‌شده: ${_amountFormat.format(paid)} ریال',
                              ),
                              Text(
                                'مانده: ${_amountFormat.format(remaining)} ریال',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 620) {
                              return Column(
                                children: [
                                  SizedBox(height: 100, child: receiptList),
                                  const Divider(height: 8),
                                  Expanded(child: receiptDetails),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                SizedBox(width: 230, child: receiptList),
                                const VerticalDivider(width: 12),
                                Expanded(child: receiptDetails),
                              ],
                            );
                          },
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
              );
            },
          ),
        ),
      );
    } finally {
      searchController.dispose();
    }
  }

  Future<void> _deleteWorkItem(Map<String, dynamic> workItem) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف خدمات/خرید'),
          content: Text('«${workItem['title']}» حذف شود؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    try {
      await DatabaseService.instance.deleteWorkItem(
        workItem['work_item_id'] as int,
      );
      await _loadData();
      _showMessage('خدمات/خرید حذف شد.');
    } catch (error) {
      _showMessage('حذف خدمات/خرید ناموفق بود: $error', isError: true);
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

  Future<void> _printFilteredWorkItems(
    List<Map<String, dynamic>> items,
  ) async {
    if (_isPrintingFilteredList || items.isEmpty) return;
    setState(() => _isPrintingFilteredList = true);
    try {
      final settings = await DatabaseService.instance.getAppSettings();
      await FilteredListPdfService.printWorkItems(
        rows: items,
        settings: settings,
      );
    } catch (error) {
      _showMessage('چاپ فهرست خدمات/خریدها ناموفق بود: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isPrintingFilteredList = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final visibleItems = _workItems.where((item) {
      final remaining = (item['remaining_amount'] as num).toDouble();
      final matchesStatus = _showSettled ? remaining <= 0 : remaining > 0;
      final kind = _workItemKind(item['details_json']?.toString());
      final searchable =
          '${item['title']} ${item['description']} ${item['details_json'] ?? ''} '
          '${item['person_name'] ?? ''} ${item['operating_unit'] ?? ''} '
          '${item['unit_manager_name'] ?? ''}';
      return matchesStatus &&
          (_filterFiscalYearId == null ||
              item['fiscal_year_id'] == _filterFiscalYearId) &&
          (_filterPersonId == null || item['person_id'] == _filterPersonId) &&
          (_filterUnitSignerId == null ||
              item['unit_signer_id'] == _filterUnitSignerId) &&
          (_filterKind == null || kind == _filterKind) &&
          (query.isEmpty ||
              normalizeDigits(searchable)
                  .toLowerCase()
                  .contains(normalizeDigits(query).toLowerCase()));
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: appNavigationDrawer(context),
        appBar: AppBar(
          title: const Text('خدمات/خریدها و مانده پرداخت'),
          actions: [
            IconButton(
              tooltip: 'به‌روزرسانی',
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: FilledButton.icon(
                onPressed: _showCreateDialog,
                icon: const Icon(Icons.add),
                label: const Text('تعریف خدمات/خرید'),
              ),
            ),
          ],
        ),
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
                        const fieldDecoration = InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        );
                        final filterStyle = TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurface,
                        );
                        final dropdownTextStyle = TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurface,
                        );
                        final colors = Theme.of(context).colorScheme;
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
                                decoration: fieldDecoration.copyWith(
                                  labelText: 'جستجو در عنوان، ذینفع، جزئیات و واحد',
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
                              width: fieldWidth(170),
                              child: DropdownButtonFormField<int?>(
                                initialValue: _filterFiscalYearId,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: fieldDecoration.copyWith(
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
                                      'همه سال‌های مالی',
                                      textAlign: TextAlign.right,
                                      style: dropdownTextStyle,
                                    ),
                                  ),
                                  for (final year in _fiscalYears)
                                    DropdownMenuItem<int?>(
                                      value: year['id'] as int,
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Text(
                                        year['title'].toString(),
                                        textAlign: TextAlign.right,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _filterFiscalYearId = value),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(155),
                              child: DropdownButtonFormField<WorkItemKind?>(
                                initialValue: _filterKind,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: fieldDecoration.copyWith(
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
                                      'خدمات و خرید',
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
                                onChanged: (value) =>
                                    setState(() => _filterKind = value),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(250),
                              child: DropdownButtonFormField<int?>(
                                initialValue: _filterUnitSignerId,
                                isExpanded: true,
                                style: filterStyle,
                                iconEnabledColor: colors.onSurface,
                                decoration: fieldDecoration.copyWith(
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
                                  for (final signer in _unitSigners)
                                    DropdownMenuItem<int?>(
                                      value: signer['id'] as int,
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: Text(
                                        '${signer['unit']} - ${signer['full_name']}',
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        style: dropdownTextStyle,
                                      ),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _filterUnitSignerId = value),
                              ),
                            ),
                            SizedBox(
                              width: fieldWidth(230),
                              child: SearchableDropdownFormField<int>(
                                labelText: 'فیلتر ذینفع',
                                value: _filterPersonId ?? 0,
                                options: [
                                  const SearchableDropdownOption<int>(
                                    value: 0,
                                    title: 'همه ذینفعان',
                                  ),
                                  for (final person in _persons)
                                    SearchableDropdownOption<int>(
                                      value: person['id'] as int,
                                      title: person['full_name'].toString(),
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
                            OutlinedButton.icon(
                              onPressed: _isPrintingFilteredList ||
                                      visibleItems.isEmpty
                                  ? null
                                  : () => _printFilteredWorkItems(visibleItems),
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
                                    : 'چاپ فهرست (${visibleItems.length})',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.pending_actions),
                          label: Text('نیازمند پرداخت'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.check_circle_outline),
                          label: Text('تسویه‌شده'),
                        ),
                      ],
                      selected: {_showSettled},
                      onSelectionChanged: (selection) {
                        setState(() => _showSettled = selection.first);
                      },
                    ),
                  ),
                  Expanded(
                    child: visibleItems.isEmpty
                        ? Center(
                            child: Text(
                              _showSettled
                                  ? 'خدمات/خرید تسویه‌شده‌ای ثبت نشده است.'
                                  : 'موردی با مانده پرداخت وجود ندارد.',
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                            itemCount: visibleItems.length,
                            itemBuilder: (context, index) {
                              final item = visibleItems[index];
                              final total = (item['total_amount'] as num)
                                  .toDouble();
                              final paid = (item['paid_amount'] as num)
                                  .toDouble();
                              final remaining =
                                  (item['remaining_amount'] as num).toDouble();
                              final matchingReceipts =
                                  _matchingPurchaseReceipts(
                                    item['details_json']?.toString(),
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
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                      onTap: () => _showWorkItemDetails(
                                        item,
                                        searchQuery: query,
                                      ),
                                      leading: Icon(
                                        remaining <= 0
                                            ? Icons.check_circle
                                            : Icons.pending_actions,
                                        color: remaining <= 0
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                      title: Text(
                                        item['title'].toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${_workItemKind(item['details_json']?.toString()) == WorkItemKind.purchase ? 'خرید' : 'خدمات'}'
                                        ' | سال: ${item['fiscal_year_title'] ?? 'نامشخص'}'
                                        ' | واحد: ${item['operating_unit'] ?? 'تعیین‌نشده'}'
                                        ' | ذینفع: ${item['person_name']}'
                                        ' | کل: ${_amountFormat.format(total)}'
                                        ' | پرداخت: ${_amountFormat.format(paid)}'
                                        ' | مانده: ${_amountFormat.format(remaining)} ریال',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Wrap(
                                        spacing: 2,
                                        children: [
                                          IconButton(
                                            tooltip: 'ویرایش',
                                            onPressed: () => _showCreateDialog(
                                              existing: item,
                                            ),
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                            ),
                                          ),
                                          if (paid == 0)
                                            IconButton(
                                              tooltip: 'حذف',
                                              onPressed: () =>
                                                  _deleteWorkItem(item),
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (matchingReceipts.isNotEmpty)
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              start: 72,
                                              end: 12,
                                              bottom: 10,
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
                                                          'خلاصه قبض انبار ${matchingReceipts[receiptIndex]['receipt']['number']}',
                                                      searchQuery:
                                                          matchingReceipts[receiptIndex]['search_query']
                                                              ?.toString() ??
                                                          '',
                                                    ),
                                                icon: const Icon(
                                                  Icons.receipt_long,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  'قبض ${matchingReceipts[receiptIndex]['receipt']['number']}'
                                                  ' (${matchingReceipts[receiptIndex]['receipt']['date']})',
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
