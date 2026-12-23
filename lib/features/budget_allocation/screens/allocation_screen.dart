import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/utils/currency_formatter.dart';
import 'package:tankhah/core/utils/list_group_positions.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';

import '../../../core/database/database_service.dart';

class AllocationScreen extends StatefulWidget {
  const AllocationScreen({super.key});

  @override
  State<AllocationScreen> createState() => _AllocationScreenState();
}

class _AllocationScreenState extends State<AllocationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _letterNumCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '1405/09/24');
  final _descCtrl = TextEditingController();
  final _historySearchCtrl = TextEditingController();
  final _numberFormat = intl.NumberFormat('#,###');

  List _projects = [];
  List _designs = [];
  List _resources = [];
  List _fasls = [];
  List _paymentTypes = [];
  List _allocationsHistory = [];

  int? _selectedProjectId;
  int? _selectedResourceId;
  int? _selectedFaslId;
  int? _selectedPaymentTypeId;
  bool _isAmendment = false;
  int? _historyDesignId;
  int? _historyProjectId;
  int? _historyResourceId;
  int? _historyFaslId;
  String _historySortBy = 'project_title';
  bool _historySortAscending = true;

  int get _activeHistoryFilterCount =>
      (_historyDesignId == null ? 0 : 1) +
      (_historyProjectId == null ? 0 : 1) +
      (_historyResourceId == null ? 0 : 1) +
      (_historyFaslId == null ? 0 : 1);

  @override
  void initState() {
    super.initState();
    _loadLookupsAndHistory();
  }

  Future<void> refreshData() async => _loadLookupsAndHistory();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _letterNumCtrl.dispose();
    _dateCtrl.dispose();
    _descCtrl.dispose();
    _historySearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLookupsAndHistory() async {
    final db = await DatabaseService.instance.database;

    final designs = await db.query('designs');
    final projects = await db.query('projects');
    final resources = await db.query('resources');
    final fasls = await db.query('fasls');
    final paymentTypes = await db.query('payment_types');

    final history = await db.rawQuery('''
      SELECT 
        al.id,
        d.id AS design_id,
        al.project_id,
        al.resource_id,
        al.fasl_id,
        al.payment_type_id,
        al.allocation_date,
        al.letter_number,
        al.amount,
        al.is_amendment,
        al.description,
        p.title AS project_title,
        d.title AS design_title,
        r.title AS resource_title,
        f.title AS fasl_title,
        pt.title AS payment_type_title
      FROM allocations al
      JOIN projects p ON al.project_id = p.id
      JOIN designs d ON p.design_id = d.id
      JOIN resources r ON al.resource_id = r.id
      JOIN fasls f ON al.fasl_id = f.id
      JOIN payment_types pt ON al.payment_type_id = pt.id
      ORDER BY d.title, d.id, r.title, f.title, pt.title, al.id DESC
    ''');

    setState(() {
      _designs = designs;
      _projects = projects;
      _resources = resources;
      _fasls = fasls;
      _paymentTypes = paymentTypes;
      _allocationsHistory = history;
      if (!_containsId(designs, _historyDesignId)) _historyDesignId = null;
      if (!_containsId(
        _projectsForDesign(_historyDesignId),
        _historyProjectId,
      )) {
        _historyProjectId = null;
      }
      if (!_containsId(
        _historyLookupOptions(
          idField: 'resource_id',
          designId: _historyDesignId,
          projectId: _historyProjectId,
        ),
        _historyResourceId,
      )) {
        _historyResourceId = null;
      }
      if (!_containsId(
        _historyLookupOptions(
          idField: 'fasl_id',
          designId: _historyDesignId,
          projectId: _historyProjectId,
          resourceId: _historyResourceId,
        ),
        _historyFaslId,
      )) {
        _historyFaslId = null;
      }

      _selectedProjectId = _selectionOrFirst(projects, _selectedProjectId);
      _selectedResourceId = _selectionOrFirst(resources, _selectedResourceId);
      _selectedFaslId = _selectionOrFirst(fasls, _selectedFaslId);
      _selectedPaymentTypeId = _selectionOrFirst(
        paymentTypes,
        _selectedPaymentTypeId,
      );
    });
  }

  bool _containsId(List rows, int? id) =>
      id != null && rows.any((row) => row['id'] == id);

  List<Map<String, dynamic>> _projectsForDesign(int? designId) => _projects
      .where((project) => designId == null || project['design_id'] == designId)
      .cast<Map<String, dynamic>>()
      .toList();

  List<Map<String, dynamic>> _historyLookupOptions({
    required String idField,
    int? designId,
    int? projectId,
    int? resourceId,
  }) {
    final availableIds = _allocationsHistory
        .where(
          (row) =>
              (designId == null || row['design_id'] == designId) &&
              (projectId == null || row['project_id'] == projectId) &&
              (resourceId == null || row['resource_id'] == resourceId),
        )
        .map((row) => row[idField])
        .toSet();
    final source = switch (idField) {
      'resource_id' => _resources,
      'fasl_id' => _fasls,
      _ => const <Map<String, dynamic>>[],
    };
    return source
        .where((item) => availableIds.contains(item['id']))
        .cast<Map<String, dynamic>>()
        .toList();
  }

  List<Map<String, dynamic>> get _visibleHistory {
    final query = _historySearchCtrl.text.trim().toLowerCase();
    final rows =
        _allocationsHistory
            .where(
              (row) =>
                  (_historyDesignId == null ||
                      row['design_id'] == _historyDesignId) &&
                  (_historyProjectId == null ||
                      row['project_id'] == _historyProjectId) &&
                  (_historyResourceId == null ||
                      row['resource_id'] == _historyResourceId) &&
                  (_historyFaslId == null ||
                      row['fasl_id'] == _historyFaslId) &&
                  (query.isEmpty ||
                      [
                        row['project_title'],
                        row['design_title'],
                        row['resource_title'],
                        row['fasl_title'],
                        row['payment_type_title'],
                        row['allocation_date'],
                        row['letter_number'],
                        row['description'],
                      ].any(
                        (value) =>
                            value?.toString().toLowerCase().contains(query) ??
                            false,
                      )),
            )
            .cast<Map<String, dynamic>>()
            .toList();
    rows.sort((a, b) {
      final comparison = a[_historySortBy]
          .toString()
          .compareTo(b[_historySortBy].toString());
      if (comparison != 0) {
        return _historySortAscending ? comparison : -comparison;
      }
      return (b['id'] as int).compareTo(a['id'] as int);
    });
    return rows;
  }

  Widget _historyFilter({
    required String label,
    required List rows,
    required int? selectedId,
    required ValueChanged<int?> onChanged,
  }) {
    return SearchableDropdownFormField<int>(
      labelText: label,
      value: selectedId ?? 0,
      options: [
        SearchableDropdownOption<int>(value: 0, title: 'همه'),
        for (final row in rows)
          SearchableDropdownOption<int>(
            value: row['id'] as int,
            title: row['title'].toString(),
          ),
      ],
      onChanged: (value) => onChanged(value == 0 ? null : value),
    );
  }

  Future<void> _showHistoryFilters() async {
    var projectId = _historyProjectId;
    var designId = _historyDesignId;
    var resourceId = _historyResourceId;
    var faslId = _historyFaslId;
    var sortBy = _historySortBy;
    var sortAscending = _historySortAscending;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'فیلتر و مرتب‌سازی تاریخچه',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'بستن',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    children: [
                      _historyFilter(
                        label: 'طرح',
                        rows: _designs.cast<Map<String, dynamic>>(),
                        selectedId: designId,
                        onChanged: (value) => setSheetState(() {
                          designId = value;
                          projectId = null;
                          resourceId = null;
                          faslId = null;
                        }),
                      ),
                      const SizedBox(height: 12),
                      _historyFilter(
                        label: 'پروژه',
                        rows: _projectsForDesign(designId),
                        selectedId: projectId,
                        onChanged: (value) => setSheetState(() {
                          projectId = value;
                          resourceId = null;
                          faslId = null;
                        }),
                      ),
                      const SizedBox(height: 12),
                      _historyFilter(
                        label: 'منبع مالی',
                        rows: _historyLookupOptions(
                          idField: 'resource_id',
                          designId: designId,
                          projectId: projectId,
                        ),
                        selectedId: resourceId,
                        onChanged: (value) => setSheetState(() {
                          resourceId = value;
                          faslId = null;
                        }),
                      ),
                      const SizedBox(height: 12),
                      _historyFilter(
                        label: 'فصل',
                        rows: _historyLookupOptions(
                          idField: 'fasl_id',
                          designId: designId,
                          projectId: projectId,
                          resourceId: resourceId,
                        ),
                        selectedId: faslId,
                        onChanged: (value) =>
                            setSheetState(() => faslId = value),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey(sortBy),
                        initialValue: sortBy,
                        decoration: const InputDecoration(
                          labelText: 'مرتب‌سازی بر اساس',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'project_title',
                            child: Text('پروژه'),
                          ),
                          DropdownMenuItem(
                            value: 'resource_title',
                            child: Text('منبع مالی'),
                          ),
                          DropdownMenuItem(
                            value: 'fasl_title',
                            child: Text('فصل'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setSheetState(() => sortBy = value);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('مرتب‌سازی صعودی'),
                        value: sortAscending,
                        onChanged: (value) =>
                            setSheetState(() => sortAscending = value),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setSheetState(() {
                        projectId = null;
                        designId = null;
                        resourceId = null;
                        faslId = null;
                        sortBy = 'project_title';
                        sortAscending = true;
                      }),
                      child: const Text('پاک‌کردن فیلترها'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _historyProjectId = projectId;
                          _historyDesignId = designId;
                          _historyResourceId = resourceId;
                          _historyFaslId = faslId;
                          _historySortBy = sortBy;
                          _historySortAscending = sortAscending;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('اعمال'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int? _selectionOrFirst(List rows, int? selectedId) {
    if (selectedId != null && rows.any((row) => row['id'] == selectedId)) {
      return selectedId;
    }
    return rows.isEmpty ? null : rows.first['id'] as int;
  }

  Future<void> _saveAllocation() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProjectId == null ||
        _selectedResourceId == null ||
        _selectedFaslId == null ||
        _selectedPaymentTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'لطفاً ابتدا اطلاعات پایه (پروژه، منبع، فصل و نوع پرداخت) را تکمیل کنید.',
          ),
        ),
      );
      return;
    }

    final amount = double.tryParse(
      _amountCtrl.text.replaceAll(',', '').trim(),
    );
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('مبلغ معتبر وارد کنید.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    try {
      await DatabaseService.instance.saveAllocation({
        'project_id': _selectedProjectId,
        'resource_id': _selectedResourceId,
        'fasl_id': _selectedFaslId,
        'payment_type_id': _selectedPaymentTypeId,
        'allocation_date': _dateCtrl.text.trim(),
        'letter_number': _letterNumCtrl.text.trim(),
        'amount': amount,
        'is_amendment': _isAmendment ? 1 : 0,
        'description': _descCtrl.text.trim(),
      });
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
      return;
    }

    if (!mounted) return;
    _amountCtrl.clear();
    _descCtrl.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isAmendment
                ? 'اصلاحیه اعتبار با موفقیت ثبت شد.'
                : 'تخصیص اولیه با موفقیت ثبت شد.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }

    await _loadLookupsAndHistory();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 850;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          drawer: appNavigationDrawer(context),
          appBar: AppBar(
            title: const Text('تخصیص اعتبار و ثبت اصلاحیه'),
            actions: [
              IconButton(
                tooltip: 'به‌روزرسانی لیست‌ها و تاریخچه',
                icon: const Icon(Icons.refresh),
                onPressed: refreshData,
              ),
            ],
            bottom: isDesktop
                ? null
                : const TabBar(
                    tabs: [
                      Tab(icon: Icon(Icons.add_card), text: 'ثبت تخصیص جدید'),
                      Tab(icon: Icon(Icons.history), text: 'تخصیص‌ها'),
                    ],
                  ),
          ),
          body: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildAllocationForm()),
                    const VerticalDivider(width: 1),
                    Expanded(flex: 3, child: _buildHistoryList()),
                  ],
                )
              : TabBarView(
                  children: [
                    _buildAllocationForm(),
                    _buildHistoryList(compact: true),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildAllocationForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('ثبت به عنوان اصلاحیه بودجه'),
            subtitle: const Text(
              'در صورت فعال بودن، به عنوان اصلاحیه در سوابق ثبت می‌شود',
            ),
            value: _isAmendment,
            onChanged: (v) => setState(() => _isAmendment = v),
          ),
          const SizedBox(height: 12),
          SearchableDropdownFormField<int>(
            labelText: 'پروژه',
            value: _selectionOrFirst(_projects, _selectedProjectId),
            options: _projects
                .map(
                  (project) => SearchableDropdownOption<int>(
                    value: project['id'] as int,
                    title: project['title'].toString(),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _selectedProjectId = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            isExpanded: true,
            value: _selectedResourceId,
            decoration: const InputDecoration(
              labelText: 'منبع مالی',
              border: OutlineInputBorder(),
            ),
            items: _resources
                .map(
                  (r) => DropdownMenuItem<int>(
                    value: r['id'] as int,
                    child: Text(
                      r['title'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedResourceId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            isExpanded: true,
            value: _selectedFaslId,
            decoration: const InputDecoration(
              labelText: 'فصل هزینه',
              border: OutlineInputBorder(),
            ),
            items: _fasls
                .map(
                  (f) => DropdownMenuItem<int>(
                    value: f['id'] as int,
                    child: Text(
                      f['title'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedFaslId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            isExpanded: true,
            value: _selectedPaymentTypeId,
            decoration: const InputDecoration(
              labelText: 'نوع اعتبار / روش پرداخت',
              border: OutlineInputBorder(),
            ),
            items: _paymentTypes
                .map(
                  (pt) => DropdownMenuItem<int>(
                    value: pt['id'] as int,
                    child: Text(
                      pt['title'].toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedPaymentTypeId = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _dateCtrl,
                  decoration: const InputDecoration(
                    labelText: 'تاریخ ابلاغ / اصلاحیه',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'الزامی' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _letterNumCtrl,
                  decoration: const InputDecoration(
                    labelText: 'شماره نامه ابلاغ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: const [
              ThousandsSeparatorInputFormatter(allowNegative: true),
            ],
            decoration: const InputDecoration(
              labelText: 'مبلغ (برای کاهش اصلاحیه از علامت منفی استفاده کنید)',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'مبلغ را وارد کنید' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descCtrl,
            decoration: const InputDecoration(
              labelText: 'توضیحات',
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _saveAllocation(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: _saveAllocation,
              icon: const Icon(Icons.check),
              label: Text(
                _isAmendment ? 'ثبت اصلاحیه اعتبار' : 'ثبت تخصیص اولیه',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList({bool compact = false}) {
    final visibleHistory = _visibleHistory;
    final designPositions = consecutiveGroupPositions(
      visibleHistory,
      (row) => row['design_id'],
    );

    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          compact
              ? Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'تاریخچه تخصیص‌ها و اصلاحیه‌ها',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _activeHistoryFilterCount == 0
                          ? 'فیلترها و مرتب‌سازی'
                          : 'فیلترها و مرتب‌سازی ($_activeHistoryFilterCount فعال)',
                      onPressed: _showHistoryFilters,
                      icon: Badge(
                        isLabelVisible: _activeHistoryFilterCount > 0,
                        label: Text('$_activeHistoryFilterCount'),
                        child: const Icon(Icons.tune),
                      ),
                    ),
                  ],
                )
              : const Text(
                  'تاریخچه تخصیص‌ها و اصلاحیه‌ها',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
          const Divider(),
          TextField(
            controller: _historySearchCtrl,
            decoration: InputDecoration(
              labelText: 'جستجو در تاریخچه',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'پاک کردن جستجو',
                onPressed: () {
                  _historySearchCtrl.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.clear),
              ),
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: 240,
                  child: _historyFilter(
                    label: 'طرح',
                    rows: _designs,
                    selectedId: _historyDesignId,
                    onChanged: (value) => setState(() {
                      _historyDesignId = value;
                      _historyProjectId = null;
                      _historyResourceId = null;
                      _historyFaslId = null;
                    }),
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: _historyFilter(
                    label: 'پروژه',
                    rows: _projectsForDesign(_historyDesignId),
                    selectedId: _historyProjectId,
                    onChanged: (value) => setState(() {
                      _historyProjectId = value;
                      _historyResourceId = null;
                      _historyFaslId = null;
                    }),
                  ),
                ),
                SizedBox(
                  width: 170,
                  child: _historyFilter(
                    label: 'منبع مالی',
                    rows: _historyLookupOptions(
                      idField: 'resource_id',
                      designId: _historyDesignId,
                      projectId: _historyProjectId,
                    ),
                    selectedId: _historyResourceId,
                    onChanged: (value) => setState(() {
                      _historyResourceId = value;
                      _historyFaslId = null;
                    }),
                  ),
                ),
                SizedBox(
                  width: 170,
                  child: _historyFilter(
                    label: 'فصل',
                    rows: _historyLookupOptions(
                      idField: 'fasl_id',
                      designId: _historyDesignId,
                      projectId: _historyProjectId,
                      resourceId: _historyResourceId,
                    ),
                    selectedId: _historyFaslId,
                    onChanged: (value) =>
                        setState(() => _historyFaslId = value),
                  ),
                ),
                SizedBox(
                  width: 170,
                  child: DropdownButtonFormField<String>(
                    value: _historySortBy,
                    decoration: const InputDecoration(
                      labelText: 'مرتب‌سازی بر اساس',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'project_title',
                        child: Text('پروژه'),
                      ),
                      DropdownMenuItem(
                        value: 'resource_title',
                        child: Text('منبع مالی'),
                      ),
                      DropdownMenuItem(value: 'fasl_title', child: Text('فصل')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _historySortBy = value);
                      }
                    },
                  ),
                ),
                IconButton(
                  tooltip: _historySortAscending ? 'صعودی' : 'نزولی',
                  onPressed: () => setState(
                    () => _historySortAscending = !_historySortAscending,
                  ),
                  icon: Icon(
                    _historySortAscending
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: visibleHistory.isEmpty
                ? Center(
                    child: Text(
                      _allocationsHistory.isEmpty
                          ? 'هنوز تخصیصی ثبت نشده است.'
                          : 'موردی مطابق جستجو و فیلترها پیدا نشد.',
                    ),
                  )
                : ListView.builder(
                    itemCount: visibleHistory.length,
                    itemBuilder: (context, index) {
                      final row = visibleHistory[index];
                      final isAmend = (row['is_amendment'] as int? ?? 0) == 1;
                      final amount = (row['amount'] as num).toDouble();
                      final rowColor = designPositions[index].groupIndex.isEven
                          ? Theme.of(context).colorScheme.surfaceContainerLow
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest;
                      final designBorderColor = alternatingBorderColor(
                        context,
                        designPositions[index].itemIndex,
                        backgroundColor: rowColor,
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(
                              color: designBorderColor,
                              width: 4,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Card(
                          color: rowColor,
                          margin: EdgeInsets.zero,
                          child: compact
                              ? Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            isAmend
                                                ? Icons.edit_note
                                                : Icons.add_circle_outline,
                                            color: isAmend
                                                ? Colors.orange.shade800
                                                : Colors.indigo,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${amount >= 0 ? '+' : ''}${_numberFormat.format(amount)}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: amount >= 0
                                                    ? Colors.green.shade800
                                                    : Colors.red.shade700,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'ویرایش',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                            ),
                                            onPressed: () =>
                                                _editAllocation(row),
                                          ),
                                          IconButton(
                                            tooltip: 'حذف',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            onPressed: () =>
                                                _deleteAllocation(row),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'طرح: ${row['design_title']}',
                                        softWrap: true,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'پروژه: ${row['project_title']}',
                                        softWrap: true,
                                      ),
                                      Text(
                                        'منبع مالی: ${row['resource_title']}',
                                        softWrap: true,
                                      ),
                                      Text(
                                        'فصل: ${row['fasl_title']} | نوع اعتبار: ${row['payment_type_title']}',
                                        softWrap: true,
                                      ),
                                      Text(
                                        'نوع ثبت: ${isAmend ? 'اصلاحیه' : 'تخصیص اولیه'} | تاریخ: ${row['allocation_date']}',
                                        softWrap: true,
                                      ),
                                      if (row['letter_number']
                                              ?.toString()
                                              .isNotEmpty ==
                                          true)
                                        Text(
                                          'شماره نامه: ${row['letter_number']}',
                                          softWrap: true,
                                        ),
                                      if (row['description']
                                              ?.toString()
                                              .trim()
                                              .isNotEmpty ==
                                          true)
                                        Text(
                                          'توضیحات: ${row['description']}',
                                          softWrap: true,
                                        ),
                                    ],
                                  ),
                                )
                              : ListTile(
                                  leading: Icon(
                                    isAmend
                                        ? Icons.edit_note
                                        : Icons.add_circle_outline,
                                    color: isAmend
                                        ? Colors.orange.shade800
                                        : Colors.indigo,
                                  ),
                                  title: Text(
                                    '${row['project_title']} | ${row['resource_title']}',
                                  ),
                                  subtitle: Text(
                                    'فصل: ${row['fasl_title']} | نوع: ${row['payment_type_title']} | تاریخ: ${row['allocation_date']}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${amount >= 0 ? '+' : ''}${_numberFormat.format(amount)}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: amount >= 0
                                                  ? Colors.green.shade800
                                                  : Colors.red.shade700,
                                            ),
                                          ),
                                          Text(
                                            isAmend ? 'اصلاحیه' : 'تخصیص اولیه',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                      IconButton(
                                        tooltip: 'ویرایش',
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () => _editAllocation(row),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف',
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => _deleteAllocation(row),
                                      ),
                                    ],
                                  ),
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

  Future<void> _editAllocation(Map<String, dynamic> row) async {
    final amountCtrl = TextEditingController(
      text: (row['amount'] as num).toString(),
    );
    final letterCtrl = TextEditingController(
      text: row['letter_number']?.toString() ?? '',
    );
    final dateCtrl = TextEditingController(
      text: row['allocation_date']?.toString() ?? '',
    );
    final descCtrl = TextEditingController(
      text: row['description']?.toString() ?? '',
    );
    bool isAmendment = (row['is_amendment'] as int? ?? 0) == 1;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('ویرایش تخصیص / اصلاحیه'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('اصلاحیه بودجه'),
                    value: isAmendment,
                    onChanged: (v) => setDialogState(() => isAmendment = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'تاریخ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: letterCtrl,
                    decoration: const InputDecoration(
                      labelText: 'شماره نامه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    inputFormatters: const [
                      ThousandsSeparatorInputFormatter(allowNegative: true),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'مبلغ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'توضیحات',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  final newAmount = double.tryParse(
                    amountCtrl.text.replaceAll(',', '').trim(),
                  );
                  if (newAmount == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('مبلغ معتبر وارد کنید.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  try {
                    await DatabaseService.instance.saveAllocation(
                      {
                        'project_id': row['project_id'],
                        'resource_id': row['resource_id'],
                        'fasl_id': row['fasl_id'],
                        'payment_type_id': row['payment_type_id'],
                        'allocation_date': dateCtrl.text.trim(),
                        'letter_number': letterCtrl.text.trim(),
                        'amount': newAmount,
                        'is_amendment': isAmendment ? 1 : 0,
                        'description': descCtrl.text.trim(),
                      },
                      allocationId: row['id'] as int,
                    );
                  } on StateError catch (error) {
                    if (mounted) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(error.message),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _loadLookupsAndHistory();
                  if (mounted) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('تخصیص/اصلاحیه ویرایش شد.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                child: const Text('ذخیره تغییرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAllocation(Map<String, dynamic> row) async {
    final id = row['id'] as int;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید حذف'),
          content: Text(
            'آیا از حذف این ردیف تخصیص/اصلاحیه برای «${row['project_title']}» مطمئن هستید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    final db = await DatabaseService.instance.database;
    await db.delete('allocations', where: 'id = ?', whereArgs: [id]);
    await _loadLookupsAndHistory();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ردیف تخصیص/اصلاحیه حذف شد.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
