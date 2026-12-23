import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/configured_persian_date_picker.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';
import 'package:tankhah/features/documents/screens/documents_list_screen.dart';

class SaveDocumentIntent extends Intent {
  const SaveDocumentIntent();
}

bool _isAutomaticUnitRole(
  Map<String, dynamic> role,
  List<Map<String, dynamic>> estimateRoles,
) {
  if (role['page_key'] == 'cover' && role['role_number'] == 1) return true;
  return role['page_key'] == 'estimate' &&
      estimateRoles.isNotEmpty &&
      estimateRoles.first['id'] == role['id'];
}

class AddRowIntent extends Intent {
  const AddRowIntent();
}

class IssueDocumentScreen extends StatefulWidget {
  final int? documentId;
  final bool showAppBar;
  final VoidCallback? onOpenDocuments;

  const IssueDocumentScreen({
    super.key,
    this.documentId,
    this.showAppBar = true,
    this.onOpenDocuments,
  });

  @override
  State<IssueDocumentScreen> createState() => _IssueDocumentScreenState();
}

class _IssueDocumentScreenState extends State<IssueDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _docNumberController = TextEditingController();
  final _accountingDocNumberController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _numberFormat = intl.NumberFormat('#,###');

  List<BudgetBalance> _liveBalances = [];
  Map<int, int> _designIdByProject = {};
  Map<int, String> _designTitleByProject = {};
  Map<int, int> _fiscalYearIdByProject = {};
  int? _activeFiscalYearId;
  List<Map<String, dynamic>> _fiscalYears = [];
  List<Map<String, dynamic>> _persons = [];
  List<Map<String, dynamic>> _personAccounts = [];
  List<Map<String, dynamic>> _workItems = [];
  List<DocumentItemInput> _items = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _editInitialized = false;
  List<Map<String, dynamic>> _signatureRoles = [];
  final Map<int, int?> _selectedSigners = {};
  final _balanceSearchController = TextEditingController();

  int? _selectedFiscalYearId;
  int? _selectedPersonId;
  int? _selectedAccountId;
  int? _balanceProjectFilterId;
  int? _balanceResourceFilterId;
  int? _balanceFaslFilterId;
  String _balanceSortField = 'project';
  bool _balanceSortAscending = true;
  Jalali _documentDate = Jalali.now();
  final Map<String, double> _originalBudgetAmounts = {};
  final Map<int, double> _originalWorkItemAmounts = {};

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDate(_documentDate);
    _loadData();
  }

  @override
  void dispose() {
    _docNumberController.dispose();
    _accountingDocNumberController.dispose();
    _descController.dispose();
    _dateController.dispose();
    _balanceSearchController.dispose();
    super.dispose();
  }

  String _formatDate(Jalali date) =>
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';

  Set<int?> _selectedUnitSignerIds(List<Map<String, dynamic>> workItems) {
    final selectedWorkIds = _items
        .map((item) => item.workItemId)
        .whereType<int>()
        .toSet();
    return workItems
        .where((work) => selectedWorkIds.contains(work['work_item_id']))
        .map((work) => work['unit_signer_id'] as int?)
        .toSet();
  }

  int? _automaticUnitSignerId(List<Map<String, dynamic>> workItems) {
    final ids = _selectedUnitSignerIds(workItems);
    if (ids.length != 1 || ids.single == null) return null;
    return ids.single;
  }

  bool get _hasUnitSignerConflict {
    final ids = _selectedUnitSignerIds(_workItems);
    return ids.length > 1 || ids.contains(null);
  }

  String _automaticUnitSignerSubtitle() {
    final selectedIds = _items
        .map((item) => item.workItemId)
        .whereType<int>()
        .toSet();
    final works = _workItems.where(
      (work) => selectedIds.contains(work['work_item_id']),
    );
    if (works.isEmpty) {
      return 'پس از انتخاب خدمات/خرید به‌صورت خودکار تعیین می‌شود.';
    }
    if (_hasUnitSignerConflict) {
      return 'همه خدمات/خریدهای سند باید یک واحد بهره‌بردار مشترک داشته باشند.';
    }
    final work = works.first;
    return '${work['operating_unit'] ?? 'واحد بهره‌بردار تعیین نشده'}'
        '${work['unit_manager_name'] == null ? '' : ' | ${work['unit_manager_name']}'}';
  }

  Future<void> refreshData() => _loadData();

  Future<void> _loadData() async {
    try {
      final service = DatabaseService.instance;
      if (widget.documentId != null && !_editInitialized) {
        final existing = await service.getDocumentForPdf(widget.documentId!);
        if (existing == null) throw StateError('سند موردنظر پیدا نشد.');
        final document = existing['document'] as Map<String, dynamic>;
        final itemRows = (existing['items'] as List)
            .cast<Map<String, dynamic>>();
        final signatureRows = (existing['signatures'] as List)
            .cast<Map<String, dynamic>>();
        _selectedFiscalYearId = document['fiscal_year_id'] as int;
        _selectedPersonId = document['person_id'] as int;
        _selectedAccountId = document['account_id'] as int;
        _docNumberController.text = document['document_number'].toString();
        _accountingDocNumberController.text =
            document['accounting_document_number']?.toString() ?? '';
        _descController.text = document['description']?.toString() ?? '';
        final dateParts = document['document_date'].toString().split(
          RegExp(r'[/\-]'),
        );
        if (dateParts.length == 3) {
          _documentDate = Jalali(
            int.parse(dateParts[0]),
            int.parse(dateParts[1]),
            int.parse(dateParts[2]),
          );
          _dateController.text = _formatDate(_documentDate);
        }
        _items = itemRows.map((item) {
          return DocumentItemInput(
            projectId: item['project_id'] as int,
            resourceId: item['resource_id'] as int,
            faslId: item['fasl_id'] as int,
            paymentTypeId: item['payment_type_id'] as int,
            workItemId: item['work_item_id'] as int?,
            amount: (item['amount'] as num).toDouble(),
            description: item['description']?.toString() ?? '',
          );
        }).toList();
        _originalBudgetAmounts.clear();
        _originalWorkItemAmounts.clear();
        for (final item in _items) {
          final budgetKey =
              '${item.projectId}:${item.resourceId}:${item.faslId}:${item.paymentTypeId}';
          _originalBudgetAmounts.update(
            budgetKey,
            (amount) => amount + item.amount,
            ifAbsent: () => item.amount,
          );
          final workItemId = item.workItemId;
          if (workItemId != null) {
            _originalWorkItemAmounts.update(
              workItemId,
              (amount) => amount + item.amount,
              ifAbsent: () => item.amount,
            );
          }
        }
        _selectedSigners.clear();
        for (final signature in signatureRows) {
          final roleId = signature['role_id'] as int?;
          final signerId = signature['signer_id'] as int?;
          if (roleId != null) _selectedSigners[roleId] = signerId;
        }
        _editInitialized = true;
      }

      final personIdAtRequest = _selectedPersonId;
      final budgetRows = await service.getBudgetReportRows();
      final balances = budgetRows.map(BudgetBalance.fromMap).toList();
      final designIdsByProject = <int, int>{};
      final designTitlesByProject = <int, String>{};
      final fiscalYearIdsByProject = <int, int>{};
      for (final row in budgetRows) {
        final projectId = row['project_id'] as int;
        designIdsByProject[projectId] = row['design_id'] as int;
        designTitlesByProject[projectId] = row['design_title'].toString();
        fiscalYearIdsByProject[projectId] = row['fiscal_year_id'] as int;
      }
      final fiscalYears = await service.getFiscalYears();
      final persons = await service.getPersons();
      final workItems = personIdAtRequest == null
          ? <Map<String, dynamic>>[]
          : await service.getWorkItems(
              personId: personIdAtRequest,
              outstandingOnly: widget.documentId == null,
            );
      final accounts = personIdAtRequest == null
          ? <Map<String, dynamic>>[]
          : await service.getAccountsByPerson(personIdAtRequest);
      final roles = await service.getSignatureRoles();
      if (!mounted) return;

      final activeYear = fiscalYears.where((year) => year['is_active'] == 1);
      final selectedYearExists = fiscalYears.any(
        (year) => year['id'] == _selectedFiscalYearId,
      );
      final selectedPersonExists = persons.any(
        (person) => person['id'] == _selectedPersonId,
      );
      if (!selectedYearExists) {
        _selectedFiscalYearId = activeYear.isEmpty
            ? null
            : activeYear.first['id'] as int;
      }
      if (widget.documentId == null &&
          _docNumberController.text.trim().isEmpty &&
          _selectedFiscalYearId != null) {
        _docNumberController.text = await service.getNextDocumentNumber(
          _selectedFiscalYearId!,
        );
      }
      final estimateRoles =
          roles.where((role) => role['page_key'] == 'estimate').toList()..sort(
            (a, b) =>
                (a['role_number'] as int).compareTo(b['role_number'] as int),
          );
      setState(() {
        _liveBalances = balances;
        _designIdByProject = designIdsByProject;
        _designTitleByProject = designTitlesByProject;
        _fiscalYearIdByProject = fiscalYearIdsByProject;
        _activeFiscalYearId = activeYear.isEmpty
            ? null
            : activeYear.first['id'] as int;
        _fiscalYears = fiscalYears;
        _persons = persons;
        _personAccounts = accounts;
        _signatureRoles = roles;
        for (final role in roles) {
          final roleId = role['id'] as int;
          final options = (role['signers'] as List)
              .cast<Map<String, dynamic>>();
          final previousSelection = _selectedSigners[roleId];
          final lastSelection = role['last_signer_id'] as int?;
          if (previousSelection != null &&
              options.any((signer) => signer['id'] == previousSelection)) {
            _selectedSigners[roleId] = previousSelection;
          } else if (role['remember_last_selection'] == 1 &&
              lastSelection != null &&
              options.any((signer) => signer['id'] == lastSelection)) {
            _selectedSigners[roleId] = lastSelection;
          } else {
            _selectedSigners[roleId] = null;
          }
        }
        for (final role in estimateRoles) {
          final position =
              estimateRoles.indexWhere(
                (candidate) => candidate['id'] == role['id'],
              ) +
              1;
          final coverRole = roles.firstWhere(
            (candidate) =>
                candidate['page_key'] == 'cover' &&
                candidate['role_number'] == position,
            orElse: () => role,
          );
          _selectedSigners[role['id'] as int] =
              _selectedSigners[coverRole['id'] as int];
        }
        final unitSignerId = _automaticUnitSignerId(workItems);
        final coverUnitRole = roles.where(
          (role) => role['page_key'] == 'cover' && role['role_number'] == 1,
        );
        if (coverUnitRole.isNotEmpty) {
          _selectedSigners[coverUnitRole.first['id'] as int] = unitSignerId;
        }
        if (estimateRoles.isNotEmpty) {
          _selectedSigners[estimateRoles.first['id'] as int] = unitSignerId;
        }
        if (!selectedYearExists) {
          _selectedFiscalYearId = activeYear.isEmpty
              ? null
              : activeYear.first['id'] as int;
        }
        if (!selectedPersonExists) {
          _selectedPersonId = null;
          _selectedAccountId = null;
          _personAccounts = [];
          _workItems = [];
        } else if (_selectedPersonId == personIdAtRequest) {
          _workItems = workItems;
        }
        _isLoading = false;
      });
      if (_items.isEmpty && _budgetPickerBalances.isNotEmpty) _addNewRow();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage(
        'بارگذاری اطلاعات صدور سند ناموفق بود: $error',
        isError: true,
      );
    }
  }

  void _addNewRow() {
    if (_budgetPickerBalances.isEmpty) return;
    final first = _budgetPickerBalances.first;
    setState(() {
      _items.add(
        DocumentItemInput(
          projectId: first.projectId,
          resourceId: first.resourceId,
          faslId: first.faslId,
          paymentTypeId: first.paymentTypeId,
          amount: 0,
        ),
      );
    });
  }

  double _getEffectiveRemaining(BudgetBalance balance) {
    final budgetKey =
        '${balance.projectId}:${balance.resourceId}:${balance.faslId}:${balance.paymentTypeId}';
    final pending = _items
        .where(
          (item) =>
              item.projectId == balance.projectId &&
              item.resourceId == balance.resourceId &&
              item.faslId == balance.faslId &&
              item.paymentTypeId == balance.paymentTypeId,
        )
        .fold<double>(0, (sum, item) => sum + item.amount);
    return balance.remainingBalance +
        (_originalBudgetAmounts[budgetKey] ?? 0) -
        pending;
  }

  double _getWorkItemRemaining(int workItemId) {
    final workItem = _workItems.firstWhere(
      (item) => item['work_item_id'] == workItemId,
    );
    final pending = _items
        .where((item) => item.workItemId == workItemId)
        .fold<double>(0, (sum, item) => sum + item.amount);
    return (workItem['remaining_amount'] as num).toDouble() +
        (_originalWorkItemAmounts[workItemId] ?? 0) -
        pending;
  }

  List<SearchableDropdownFilter> _budgetPickerFilters() {
    final designs = <String, String>{};
    final projects = <String, String>{};
    final resources = <String, String>{};
    final fasls = <String, String>{};
    final paymentTypes = <String, String>{};
    for (final balance in _budgetPickerBalances) {
      final designId = _designIdByProject[balance.projectId];
      final designTitle = _designTitleByProject[balance.projectId];
      if (designId != null && designTitle != null) {
        designs[designId.toString()] = designTitle;
      }
      projects[balance.projectId.toString()] = balance.projectTitle;
      resources[balance.resourceId.toString()] = balance.resourceTitle;
      fasls[balance.faslId.toString()] = balance.faslTitle;
      paymentTypes[balance.paymentTypeId.toString()] =
          balance.paymentTypeTitle;
    }

    SearchableDropdownFilter filter({
      required String key,
      required String label,
      required String allLabel,
      required Map<String, String> values,
    }) {
      final entries = values.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      return SearchableDropdownFilter(
        key: key,
        label: label,
        allLabel: allLabel,
        options: entries
            .map(
              (entry) => SearchableDropdownFilterOption(
                value: entry.key,
                title: entry.value,
              ),
            )
            .toList(),
      );
    }

    return [
      filter(
        key: 'design',
        label: 'طرح',
        allLabel: 'همه طرح‌ها',
        values: designs,
      ),
      filter(
        key: 'project',
        label: 'پروژه',
        allLabel: 'همه پروژه‌ها',
        values: projects,
      ),
      filter(
        key: 'resource',
        label: 'منبع',
        allLabel: 'همه منابع',
        values: resources,
      ),
      filter(
        key: 'fasl',
        label: 'فصل',
        allLabel: 'همه فصل‌ها',
        values: fasls,
      ),
      filter(
        key: 'paymentType',
        label: 'نوع اعتبار/روش پرداخت',
        allLabel: 'همه انواع',
        values: paymentTypes,
      ),
    ];
  }

  List<BudgetBalance> get _budgetPickerBalances {
    final fiscalYearId = widget.documentId == null
        ? _activeFiscalYearId
        : _selectedFiscalYearId;
    if (fiscalYearId == null) return [];
    return _liveBalances
        .where(
          (balance) => _fiscalYearIdByProject[balance.projectId] == fiscalYearId,
        )
        .toList();
  }

  Future<void> _selectPerson(int? personId) async {
    if (personId == null) {
      setState(() {
        _selectedPersonId = null;
        _selectedAccountId = null;
        _personAccounts = [];
        _workItems = [];
        _items = _items.map(_emptyPayment).toList();
        _descController.clear();
        _syncAutomaticUnitSigner();
      });
      return;
    }

    setState(() {
      _selectedPersonId = personId;
      _selectedAccountId = null;
      _personAccounts = [];
      _workItems = [];
      _items = _items.map(_emptyPayment).toList();
      _descController.clear();
      _syncAutomaticUnitSigner();
    });
    final accounts = await DatabaseService.instance.getAccountsByPerson(
      personId,
    );
    final workItems = await DatabaseService.instance.getWorkItems(
      personId: personId,
      outstandingOnly: true,
    );
    if (!mounted || _selectedPersonId != personId) return;
    setState(() {
      _personAccounts = accounts;
      _workItems = workItems;
      _selectedAccountId = accounts.length == 1
          ? accounts.first['id'] as int
          : null;
      _items = _items.map(_emptyPayment).toList();
      _descController.clear();
    });
  }

  void _syncAutomaticUnitSigner() {
    final signerId = _automaticUnitSignerId(_workItems);
    for (final role in _signatureRoles) {
      if (role['page_key'] == 'cover' && role['role_number'] == 1) {
        _selectedSigners[role['id'] as int] = signerId;
      }
    }
    final estimateRoles =
        _signatureRoles.where((role) => role['page_key'] == 'estimate').toList()
          ..sort(
            (a, b) =>
                (a['role_number'] as int).compareTo(b['role_number'] as int),
          );
    if (estimateRoles.isNotEmpty) {
      _selectedSigners[estimateRoles.first['id'] as int] = signerId;
    }
  }

  DocumentItemInput _emptyPayment(DocumentItemInput item) {
    return DocumentItemInput(
      projectId: item.projectId,
      resourceId: item.resourceId,
      faslId: item.faslId,
      paymentTypeId: item.paymentTypeId,
      amount: 0,
    );
  }

  Future<void> _selectDocumentDate() async {
    final date = await showConfiguredPersianDatePicker(
      context: context,
      initialDate: _documentDate,
      firstDate: Jalali(1300),
      lastDate: Jalali(1500),
      locale: const Locale('fa', 'IR'),
      textDirection: TextDirection.rtl,
    );
    if (date == null || !mounted) return;
    setState(() {
      _documentDate = date;
      _dateController.text = _formatDate(date);
    });
  }

  void _updateDescriptionFromWorkItems() {
    final selectedWorkIds = _items
        .map((item) => item.workItemId)
        .whereType<int>()
        .toSet();
    final selectedWorks = _workItems.where(
      (work) => selectedWorkIds.contains(work['work_item_id']),
    );
    final descriptions = selectedWorks.map((work) {
      final description = work['description']?.toString().trim() ?? '';
      final title = work['title'].toString();
      return description.isEmpty ? title : '$title: $description';
    }).toList();
    _descController.text = descriptions.join('، ');
  }

  Future<void> _saveDocument() async {
    if (_isSaving) return;
    if (_items.isEmpty) {
      _showMessage('سند باید دست‌کم یک ردیف داشته باشد.', isError: true);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await DatabaseService.instance.insertDocumentWithValidation(
        documentId: widget.documentId,
        fiscalYearId: _selectedFiscalYearId!,
        docNumber: _docNumberController.text.trim(),
        accountingDocumentNumber: _accountingDocNumberController.text.trim(),
        docDate: _dateController.text,
        personId: _selectedPersonId!,
        accountId: _selectedAccountId!,
        description: _descController.text.trim(),
        items: _items,
        signerSelections: {
          for (final entry in _selectedSigners.entries)
            if (entry.value != null) entry.key: entry.value!,
        },
      );
      if (!mounted) return;

      if (widget.documentId != null) {
        _showMessage('سند با موفقیت ویرایش شد.');
        Navigator.of(context).pop(true);
      } else {
        _docNumberController.clear();
        _accountingDocNumberController.clear();
        _descController.clear();
        setState(() {
          _items = [];
          _isSaving = false;
          _selectedSigners.clear();
        });
        _showSavedMessage();
        await _loadData();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('ثبت سند ناموفق بود: $error', isError: true);
    }
  }

  void _showSavedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('سند با موفقیت ثبت شد.'),
        action: SnackBarAction(
          label: 'تولید PDF',
          onPressed: widget.onOpenDocuments ?? _openDocuments,
        ),
      ),
    );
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

  Future<void> _openDocuments() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DocumentsListScreen()),
    );
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width > 850;

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyS):
            const SaveDocumentIntent(),
        LogicalKeySet(LogicalKeyboardKey.alt, LogicalKeyboardKey.keyN):
            const AddRowIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          SaveDocumentIntent: CallbackAction<SaveDocumentIntent>(
            onInvoke: (_) => _saveDocument(),
          ),
          AddRowIntent: CallbackAction<AddRowIntent>(
            onInvoke: (_) => _addNewRow(),
          ),
        },
        child: Focus(
          autofocus: true,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              drawer: widget.showAppBar ? appNavigationDrawer(context) : null,
              appBar: widget.showAppBar
                  ? AppBar(
                      title: Text(
                        widget.documentId == null
                            ? 'صدور سند مالی جدید'
                            : 'ویرایش سند مالی',
                      ),
                      actions: [
                        IconButton(
                          tooltip: 'اسناد ثبت‌شده و تولید PDF',
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          onPressed: _openDocuments,
                        ),
                        if (isDesktop)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Center(
                              child: Text(
                                'ذخیره (Ctrl+S) | ردیف جدید (Alt+N)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: 'به‌روزرسانی اطلاعات',
                          icon: const Icon(Icons.refresh),
                          onPressed: refreshData,
                        ),
                      ],
                    )
                  : null,
              body: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildFormArea()),
                        const VerticalDivider(width: 1),
                        Expanded(flex: 2, child: _buildLiveBalancesPanel()),
                      ],
                    )
                  : Column(
                      children: [
                        ExpansionTile(
                          title: const Text(
                            'مشاهده مانده منابع مالی (کلیک کنید)',
                          ),
                          children: [
                            SizedBox(
                              height: 420,
                              child: _buildLiveBalancesPanel(),
                            ),
                          ],
                        ),
                        Expanded(child: _buildFormArea()),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  List<SearchableDropdownOption<int>> _balanceFilterOptions({
    required int Function(BudgetBalance) idFor,
    required String Function(BudgetBalance) titleFor,
    String? Function(BudgetBalance)? subtitleFor,
    required String allTitle,
  }) {
    final optionsById = <int, SearchableDropdownOption<int>>{};
    for (final balance in _liveBalances) {
      final id = idFor(balance);
      optionsById.putIfAbsent(
        id,
        () => SearchableDropdownOption<int>(
          value: id,
          title: titleFor(balance),
          subtitle: subtitleFor?.call(balance),
        ),
      );
    }
    final options = optionsById.values.toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    return [
      SearchableDropdownOption<int>(value: -1, title: allTitle),
      ...options,
    ];
  }

  Widget _balanceFilter({
    required String label,
    required int? selectedId,
    required List<SearchableDropdownOption<int>> options,
    required ValueChanged<int?> onChanged,
  }) {
    return SizedBox(
      width: 150,
      child: SearchableDropdownFormField<int>(
        labelText: label,
        value: selectedId ?? -1,
        options: options,
        onChanged: (value) => onChanged(value == -1 ? null : value),
      ),
    );
  }

  List<BudgetBalance> _filteredLiveBalances() {
    final query = _balanceSearchController.text.trim().toLowerCase();
    final balances = _liveBalances.where((balance) {
      final searchable =
          '${balance.projectTitle} ${balance.projectShortTitle ?? ''} '
                  '${balance.resourceTitle} ${balance.resourceShortTitle ?? ''} '
                  '${balance.faslTitle} ${balance.faslShortTitle ?? ''} '
                  '${balance.paymentTypeTitle}'
              .toLowerCase();
      return (query.isEmpty || searchable.contains(query)) &&
          (_balanceProjectFilterId == null ||
              balance.projectId == _balanceProjectFilterId) &&
          (_balanceResourceFilterId == null ||
              balance.resourceId == _balanceResourceFilterId) &&
          (_balanceFaslFilterId == null ||
              balance.faslId == _balanceFaslFilterId);
    }).toList();
    balances.sort((a, b) {
      final comparison = switch (_balanceSortField) {
        'resource' => a.resourceTitle.compareTo(b.resourceTitle),
        'fasl' => a.faslTitle.compareTo(b.faslTitle),
        _ => a.projectTitle.compareTo(b.projectTitle),
      };
      return _balanceSortAscending ? comparison : -comparison;
    });
    return balances;
  }

  Widget _buildLiveBalancesPanel() {
    final selectedKeys = _items
        .map(
          (item) =>
              '${item.projectId}:${item.resourceId}:${item.faslId}:${item.paymentTypeId}',
        )
        .toSet();
    final balances = _filteredLiveBalances();
    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'وضعیت لحظه‌ای منابع و اعتبارات',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _balanceSearchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'جستجو در پروژه، منبع و فصل',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _balanceFilter(
                label: 'پروژه',
                selectedId: _balanceProjectFilterId,
                options: _balanceFilterOptions(
                  idFor: (balance) => balance.projectId,
                  titleFor: (balance) => balance.projectTitle,
                  subtitleFor: (balance) => balance.projectShortTitle,
                  allTitle: 'همه پروژه‌ها',
                ),
                onChanged: (value) =>
                    setState(() => _balanceProjectFilterId = value),
              ),
              _balanceFilter(
                label: 'منبع',
                selectedId: _balanceResourceFilterId,
                options: _balanceFilterOptions(
                  idFor: (balance) => balance.resourceId,
                  titleFor: (balance) => balance.resourceTitle,
                  subtitleFor: (balance) => balance.resourceShortTitle,
                  allTitle: 'همه منابع',
                ),
                onChanged: (value) =>
                    setState(() => _balanceResourceFilterId = value),
              ),
              _balanceFilter(
                label: 'فصل',
                selectedId: _balanceFaslFilterId,
                options: _balanceFilterOptions(
                  idFor: (balance) => balance.faslId,
                  titleFor: (balance) => balance.faslTitle,
                  subtitleFor: (balance) => balance.faslShortTitle,
                  allTitle: 'همه فصل‌ها',
                ),
                onChanged: (value) =>
                    setState(() => _balanceFaslFilterId = value),
              ),
              SizedBox(
                width: 170,
                child: Row(
                  children: [
                    Expanded(
                      child: SearchableDropdownFormField<String>(
                        labelText: 'مرتب‌سازی',
                        value: _balanceSortField,
                        options: const [
                          SearchableDropdownOption(
                            value: 'project',
                            title: 'پروژه',
                          ),
                          SearchableDropdownOption(
                            value: 'resource',
                            title: 'منبع',
                          ),
                          SearchableDropdownOption(value: 'fasl', title: 'فصل'),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _balanceSortField = value);
                          }
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: _balanceSortAscending
                          ? 'مرتب‌سازی نزولی'
                          : 'مرتب‌سازی صعودی',
                      onPressed: () => setState(
                        () => _balanceSortAscending = !_balanceSortAscending,
                      ),
                      icon: Icon(
                        _balanceSortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: balances.isEmpty
                ? const Center(
                    child: Text('مانده‌ای با فیلترهای انتخاب‌شده پیدا نشد.'),
                  )
                : ListView.builder(
                    itemCount: balances.length,
                    itemBuilder: (context, index) {
                      final balance = balances[index];
                      final remaining = _getEffectiveRemaining(balance);
                      final isOver = remaining < 0;
                      final selected = selectedKeys.contains(
                        '${balance.projectId}:${balance.resourceId}:${balance.faslId}:${balance.paymentTypeId}',
                      );
                      final rowColor = isOver
                          ? Colors.red.shade50
                          : selected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : index.isEven
                          ? Theme.of(context).colorScheme.surfaceContainerLow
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
                        child: ListTile(
                          title: Text(
                            '${balance.projectTitle} - ${balance.resourceTitle}',
                          ),
                          subtitle: Text(
                            'فصل: ${balance.faslTitle} | نوع: ${balance.paymentTypeTitle}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'مانده: ${_numberFormat.format(remaining)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isOver
                                      ? Colors.red
                                      : Colors.green.shade700,
                                ),
                              ),
                              Text(
                                'کل: ${_numberFormat.format(balance.totalAllocated)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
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
    );
  }

  Widget _buildFormArea() {
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 560;
                final fields = [
                  _buildFiscalYearPicker(),
                  _buildDatePicker(),
                  _buildDocumentNumberField(),
                ];
                return compact
                    ? Column(
                        children: [
                          for (final field in fields) ...[
                            field,
                            const SizedBox(height: 12),
                          ],
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: fields[0]),
                          const SizedBox(width: 12),
                          Expanded(child: fields[1]),
                          const SizedBox(width: 12),
                          Expanded(child: fields[2]),
                        ],
                      );
              },
            ),
            const SizedBox(height: 12),
            _buildAccountingDocumentNumberField(),
            const SizedBox(height: 12),
            _buildPersonPicker(),
            const SizedBox(height: 12),
            _buildAccountPicker(),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'توضیحات سند',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 520;
                final addButton = ElevatedButton.icon(
                  onPressed: _liveBalances.isEmpty ? null : _addNewRow,
                  icon: const Icon(Icons.add),
                  label: Text(
                    compact ? 'افزودن ردیف' : 'افزودن ردیف (Alt+N)',
                  ),
                );
                const heading = Text(
                  'ردیف‌های خدمات/خرید و مصرف بودجه',
                  style: TextStyle(fontWeight: FontWeight.bold),
                );
                return compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          heading,
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Tooltip(
                              message: 'میان‌بر: Alt+N',
                              child: addButton,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const Expanded(child: heading),
                          addButton,
                        ],
                      );
              },
            ),
            if (_selectedPersonId != null && _workItems.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'برای این ذینفع خدمات/خریدِ دارای مانده تعریف نشده است.',
                  style: TextStyle(color: Colors.deepOrange),
                ),
              ),
            const SizedBox(height: 8),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildItemCard(index, item);
            }),
            const SizedBox(height: 12),
            _buildSignatureSelection('cover', 'امضاکنندگان روکش سند'),
            const SizedBox(height: 10),
            _buildSignatureSelection('estimate', 'امضاکنندگان برآورد'),
            if (_liveBalances.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'برای صدور سند، ابتدا تخصیص اعتبار ثبت کنید.',
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveDocument,
                icon: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving
                      ? 'در حال ذخیره…'
                      : widget.documentId == null
                      ? 'ثبت نهایی سند (Ctrl+S)'
                      : 'ذخیره تغییرات سند',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignatureSelection(String pageKey, String heading) {
    final roles = _signatureRoles
        .where((role) => role['page_key'] == pageKey)
        .toList();
    final estimateRoles =
        _signatureRoles.where((role) => role['page_key'] == 'estimate').toList()
          ..sort(
            (a, b) =>
                (a['role_number'] as int).compareTo(b['role_number'] as int),
          );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(heading, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final role in roles) ...[
              if (_isAutomaticUnitRole(role, estimateRoles))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(role['title'].toString()),
                  subtitle: Text(_automaticUnitSignerSubtitle()),
                )
              else if (pageKey == 'estimate')
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(role['title'].toString()),
                  subtitle: Text(
                    _signatureNameFor(role) ?? 'همان امضاکننده روکش سند',
                  ),
                )
              else
                DropdownButtonFormField<int>(
                  initialValue: _selectedSigners[role['id'] as int],
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: '${role['role_number']} - ${role['title']}',
                    border: const OutlineInputBorder(),
                  ),
                  items: (role['signers'] as List<Map<String, dynamic>>)
                      .map(
                        (signer) => DropdownMenuItem<int>(
                          value: signer['id'] as int,
                          child: Text(
                            signer['full_name'].toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSigners[role['id'] as int] = value;
                      final estimateRoles =
                          _signatureRoles
                              .where(
                                (candidate) =>
                                    candidate['page_key'] == 'estimate',
                              )
                              .toList()
                            ..sort(
                              (a, b) => (a['role_number'] as int).compareTo(
                                b['role_number'] as int,
                              ),
                            );
                      for (
                        var index = 0;
                        index < estimateRoles.length;
                        index++
                      ) {
                        if (index + 1 == role['role_number']) {
                          _selectedSigners[estimateRoles[index]['id'] as int] =
                              value;
                        }
                      }
                    });
                  },
                  validator: (value) {
                    final options = role['signers'] as List;
                    return options.isNotEmpty && value == null
                        ? 'امضاکننده را برای این عنوان انتخاب کنید.'
                        : null;
                  },
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  String? _signatureNameFor(Map<String, dynamic> role) {
    final selectedId = _selectedSigners[role['id'] as int];
    if (selectedId == null) return null;
    for (final signer
        in (role['signers'] as List).cast<Map<String, dynamic>>()) {
      if (signer['id'] == selectedId) return signer['full_name'].toString();
    }
    return null;
  }

  Widget _buildFiscalYearPicker() {
    return SearchableDropdownFormField<int>(
      labelText: 'سال مالی',
      value: _selectedFiscalYearId,
      options: _fiscalYears
          .map(
            (year) => SearchableDropdownOption<int>(
              value: year['id'] as int,
              title:
                  '${year['title']}${year['is_active'] == 1 ? ' (فعال)' : ''}',
            ),
          )
          .toList(),
      onChanged: (value) async {
        setState(() => _selectedFiscalYearId = value);
        if (value != null && widget.documentId == null) {
          final next = await DatabaseService.instance.getNextDocumentNumber(
            value,
          );
          if (mounted) setState(() => _docNumberController.text = next);
        }
      },
      validator: (value) => value == null ? 'سال مالی را انتخاب کنید.' : null,
    );
  }

  Widget _buildDatePicker() {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      onTap: _selectDocumentDate,
      decoration: const InputDecoration(
        labelText: 'تاریخ سند',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_month),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? 'تاریخ سند را انتخاب کنید.' : null,
    );
  }

  Widget _buildDocumentNumberField() {
    return TextFormField(
      controller: _docNumberController,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'شماره سند',
        border: OutlineInputBorder(),
      ),
      validator: (value) => value == null || value.trim().isEmpty
          ? 'شماره سند الزامی است.'
          : null,
    );
  }

  Widget _buildAccountingDocumentNumberField() {
    return TextFormField(
      controller: _accountingDocNumberController,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'شماره سند حسابداری (اختیاری)',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildPersonPicker() {
    return SearchableDropdownFormField<int>(
      labelText: 'شخص حقیقی/حقوقی (ذینفع)',
      value: _selectedPersonId,
      options: _persons
          .map(
            (person) => SearchableDropdownOption<int>(
              value: person['id'] as int,
              title: person['full_name'].toString(),
              subtitle: person['national_id']?.toString(),
            ),
          )
          .toList(),
      onChanged: _selectPerson,
      validator: (value) => value == null ? 'ذینفع را انتخاب کنید.' : null,
    );
  }

  Widget _buildAccountPicker() {
    final selectedAccount = _personAccounts.where(
      (account) => account['id'] == _selectedAccountId,
    );
    final account = selectedAccount.isEmpty ? null : selectedAccount.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchableDropdownFormField<int>(
          labelText: 'حساب مقصد',
          value: _selectedAccountId,
          options: _personAccounts
              .map(
                (account) => SearchableDropdownOption<int>(
                  value: account['id'] as int,
                  title: '${account['bank_name']}',
                  subtitle: 'شبا: ${account['sheba_number']}',
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedAccountId = value),
          validator: (value) =>
              value == null ? 'برای این شخص حساب بانکی ثبت/انتخاب کنید.' : null,
        ),
        if (account != null)
          Padding(
            padding: const EdgeInsets.only(top: 5, right: 8),
            child: Text(
              'بانک: ${account['bank_name']}'
              '${account['account_number'] == null || account['account_number'].toString().isEmpty ? '' : ' | شماره حساب: ${account['account_number']}'}'
              ' | شبا: ${account['sheba_number']}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _buildItemCard(int index, DocumentItemInput item) {
    final selectedBalance = _liveBalances.where(
      (balance) =>
          balance.projectId == item.projectId &&
          balance.resourceId == item.resourceId &&
          balance.faslId == item.faslId &&
          balance.paymentTypeId == item.paymentTypeId,
    );
    final selectedWork = _workItems.where(
      (work) => work['work_item_id'] == item.workItemId,
    );
    final workItemPicker = SearchableDropdownFormField<int>(
      labelText: 'خدمات/خرید و شخص دریافت‌کننده',
      value: selectedWork.isEmpty ? null : item.workItemId,
      options: _workItems.map((work) {
        final due = (work['remaining_amount'] as num).toDouble();
        return SearchableDropdownOption<int>(
          value: work['work_item_id'] as int,
          title: work['title'].toString(),
          subtitle:
              'واحد: ${work['operating_unit'] ?? 'تعیین‌نشده'}'
              '${work['unit_manager_name'] == null ? '' : ' | مدیر: ${work['unit_manager_name']}'}'
              ' | مانده: ${_numberFormat.format(due)} ریال',
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _items[index] = DocumentItemInput(
            projectId: item.projectId,
            resourceId: item.resourceId,
            faslId: item.faslId,
            paymentTypeId: item.paymentTypeId,
            workItemId: value,
            amount: 0,
          );
          _syncAutomaticUnitSigner();
          _updateDescriptionFromWorkItems();
        });
      },
      validator: (value) =>
          value == null ? 'خدمات/خرید را انتخاب کنید.' : null,
      alternatingItemColors: true,
    );
    final workItemRemaining = selectedWork.isEmpty
        ? null
        : _getWorkItemRemaining(item.workItemId!);
    final workItemRemainingField = InputDecorator(
      decoration: const InputDecoration(
        labelText: 'مانده خدمات/خرید (ریال)',
        border: OutlineInputBorder(),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          workItemRemaining == null
              ? 'پس از انتخاب نمایش داده می‌شود'
              : _numberFormat.format(workItemRemaining),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: workItemRemaining != null && workItemRemaining < 0
                ? Colors.red
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
    return Card(
      key: ValueKey(item),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 620) {
                  return Column(
                    children: [
                      workItemPicker,
                      const SizedBox(height: 8),
                      workItemRemainingField,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: workItemPicker),
                    const SizedBox(width: 8),
                    SizedBox(width: 210, child: workItemRemainingField),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            SearchableDropdownFormField<BudgetBalance>(
              labelText: 'محل اعتبار (پروژه/منبع/فصل/نوع پرداخت)',
              value: selectedBalance.isEmpty ? null : selectedBalance.first,
              filters: _budgetPickerFilters(),
              cascadeFilters: true,
              alternatingItemColors: true,
              options: _budgetPickerBalances.map((balance) {
                final compact = MediaQuery.sizeOf(context).width < 600;
                final projectTitle =
                    compact && (balance.projectShortTitle?.isNotEmpty ?? false)
                    ? balance.projectShortTitle!
                    : balance.projectTitle;
                final resourceTitle =
                    compact && (balance.resourceShortTitle?.isNotEmpty ?? false)
                    ? balance.resourceShortTitle!
                    : balance.resourceTitle;
                final faslTitle =
                    compact && (balance.faslShortTitle?.isNotEmpty ?? false)
                    ? balance.faslShortTitle!
                    : balance.faslTitle;
                final designId = _designIdByProject[balance.projectId];
                return SearchableDropdownOption<BudgetBalance>(
                  value: balance,
                  title:
                      '$projectTitle | $resourceTitle | $faslTitle (${balance.paymentTypeTitle})',
                  filterValues: {
                    if (designId != null) 'design': designId.toString(),
                    'project': balance.projectId.toString(),
                    'resource': balance.resourceId.toString(),
                    'fasl': balance.faslId.toString(),
                    'paymentType': balance.paymentTypeId.toString(),
                  },
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  item.projectId = value.projectId;
                  item.resourceId = value.resourceId;
                  item.faslId = value.faslId;
                  item.paymentTypeId = value.paymentTypeId;
                });
              },
              validator: (value) =>
                  value == null ? 'محل اعتبار را انتخاب کنید.' : null,
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey('amount-$index-${item.hashCode}'),
                    initialValue: item.amount > 0
                        ? _numberFormat.format(item.amount)
                        : '',
                    keyboardType: TextInputType.number,
                    inputFormatters: const [ThousandsSeparatorInputFormatter()],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'مبلغ پرداخت این سند (ریال)',
                    ),
                    onChanged: (value) {
                      item.amount = parseCurrencyAmount(value) ?? 0;
                      setState(() {});
                    },
                    validator: (value) {
                      final amount = parseCurrencyAmount(value ?? '') ?? 0;
                      if (amount <= 0) return 'مبلغ نامعتبر';
                      final balance = _liveBalances.where(
                        (candidate) =>
                            candidate.projectId == item.projectId &&
                            candidate.resourceId == item.resourceId &&
                            candidate.faslId == item.faslId &&
                            candidate.paymentTypeId == item.paymentTypeId,
                      );
                      if (balance.isEmpty ||
                          _getEffectiveRemaining(balance.first) < 0) {
                        return 'بیش از مانده اعتبار!';
                      }
                      final workId = item.workItemId;
                      if (workId == null || _getWorkItemRemaining(workId) < 0) {
                        return 'بیش از مانده خدمات/خرید!';
                      }
                      return null;
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'حذف ردیف',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() => _items.removeAt(index));
                    _updateDescriptionFromWorkItems();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
