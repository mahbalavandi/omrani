import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';
import 'package:tankhah/core/utils/list_group_positions.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/features/base_definitions/widgets/definition_filter_bar.dart';

import '../../../core/database/database_service.dart';

Color _alternatingRowColor(BuildContext context, int index) {
  final colors = Theme.of(context).colorScheme;
  return index.isEven
      ? colors.surfaceContainerLow
      : colors.surfaceContainerHighest;
}

class BaseDefinitionsScreen extends StatefulWidget {
  const BaseDefinitionsScreen({super.key});

  @override
  State<BaseDefinitionsScreen> createState() => _BaseDefinitionsScreenState();
}

class _BaseDefinitionsScreenState extends State<BaseDefinitionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<Map<String, dynamic>> _fiscalYears = [];
  List<Map<String, dynamic>> _designs = [];
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _resources = [];
  List<Map<String, dynamic>> _fasls = [];
  List<Map<String, dynamic>> _paymentTypes = [];
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _budgetBalances = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _refreshAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    final db = await DatabaseService.instance.database;

    final fys = await db.query('fiscal_years', orderBy: 'id DESC');
    final designs = await db.rawQuery('''
      SELECT d.*, fy.title AS fiscal_year_title
      FROM designs d
      JOIN fiscal_years fy ON d.fiscal_year_id = fy.id
      ORDER BY d.id DESC
    ''');
    final projects = await db.rawQuery('''
      SELECT p.*, d.title AS design_title, fy.title AS fiscal_year_title
      FROM projects p
      JOIN designs d ON p.design_id = d.id
      JOIN fiscal_years fy ON d.fiscal_year_id = fy.id
      ORDER BY d.title, d.id, p.title
    ''');
    final resources = await db.query('resources', orderBy: 'id DESC');
    final paymentTypes = await db.query('payment_types', orderBy: 'id DESC');
    final fasls = await db.rawQuery('''
      SELECT f.*, r.title AS resource_title
      FROM fasls f
      LEFT JOIN resources r ON f.resource_id = r.id
      ORDER BY f.id DESC
    ''');
    final assignments = await db.rawQuery('''
      SELECT DISTINCT
        a.project_id,
        a.resource_id,
        a.fasl_id,
        a.payment_type_id,
        d.id AS design_id,
        d.fiscal_year_id
      FROM allocations a
      JOIN projects p ON a.project_id = p.id
      JOIN designs d ON p.design_id = d.id
    ''');
    final budgetBalances = await db.query('budget_balances');

    if (!mounted) return;
    setState(() {
      _fiscalYears = fys;
      _designs = designs;
      _projects = projects;
      _resources = resources;
      _fasls = fasls;
      _paymentTypes = paymentTypes;
      _assignments = assignments;
      _budgetBalances = budgetBalances;
    });
  }

  Future<void> refreshData() => _refreshAll();

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _deleteWithConfirm({
    required String table,
    required int id,
    required String itemLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید حذف'),
          content: Text('آیا از حذف «$itemLabel» مطمئن هستید؟'),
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

    try {
      final db = await DatabaseService.instance.database;
      await db.delete(table, where: 'id = ?', whereArgs: [id]);
      await _refreshAll();
      _showMessage('«$itemLabel» با موفقیت حذف شد.');
    } catch (e) {
      _showMessage(
        'امکان حذف وجود ندارد؛ احتمالاً این مورد در بخش‌های دیگر (طرح، پروژه، تخصیص یا سند) استفاده شده است.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: appNavigationDrawer(context),
        appBar: AppBar(
          title: const Text('تعاریف پایه (سال مالی، طرح، پروژه، منبع، فصل)'),
          actions: [
            IconButton(
              tooltip: 'به‌روزرسانی فهرست‌ها',
              icon: const Icon(Icons.refresh),
              onPressed: _refreshAll,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(icon: Icon(Icons.calendar_today), text: 'سال مالی'),
              Tab(icon: Icon(Icons.account_tree), text: 'طرح‌ها'),
              Tab(icon: Icon(Icons.engineering), text: 'پروژه‌ها'),
              Tab(icon: Icon(Icons.savings), text: 'منابع مالی'),
              Tab(icon: Icon(Icons.category), text: 'فصل‌ها'),
              Tab(icon: Icon(Icons.payments), text: 'نوع اعتبار / روش پرداخت'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _FiscalYearTab(
              items: _fiscalYears,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) => _deleteWithConfirm(
                table: 'fiscal_years',
                id: id,
                itemLabel: label,
              ),
            ),
            _DesignTab(
              fiscalYears: _fiscalYears,
              items: _designs,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) => _deleteWithConfirm(
                table: 'designs',
                id: id,
                itemLabel: label,
              ),
            ),
            _ProjectTab(
              fiscalYears: _fiscalYears,
              designs: _designs,
              items: _projects,
              budgetBalances: _budgetBalances,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) => _deleteWithConfirm(
                table: 'projects',
                id: id,
                itemLabel: label,
              ),
            ),
            _ResourceTab(
              fiscalYears: _fiscalYears,
              designs: _designs,
              projects: _projects,
              assignments: _assignments,
              items: _resources,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) => _deleteWithConfirm(
                table: 'resources',
                id: id,
                itemLabel: label,
              ),
            ),
            _FaslTab(
              fiscalYears: _fiscalYears,
              assignments: _assignments,
              resources: _resources,
              items: _fasls,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) =>
                  _deleteWithConfirm(table: 'fasls', id: id, itemLabel: label),
            ),
            _PaymentTypeTab(
              fiscalYears: _fiscalYears,
              assignments: _assignments,
              items: _paymentTypes,
              onSaved: _refreshAll,
              onNotify: _showMessage,
              onDelete: (id, label) => _deleteWithConfirm(
                table: 'payment_types',
                id: id,
                itemLabel: label,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. تب سال مالی
// ---------------------------------------------------------------------------
class _FiscalYearTab extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _FiscalYearTab({
    required this.items,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_FiscalYearTab> createState() => _FiscalYearTabState();
}

class _FiscalYearTabState extends State<_FiscalYearTab> {
  final _titleCtrl = TextEditingController();
  final _titleFocusNode = FocusNode();
  bool _isActive = true;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _addFiscalYear() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _titleFocusNode.requestFocus();
      widget.onNotify(
        'عنوان سال مالی (مثلاً ۱۴۰۵) را وارد کنید.',
        isError: true,
      );
      return;
    }
    final db = await DatabaseService.instance.database;
    if (_isActive) {
      await db.update('fiscal_years', {'is_active': 0});
    }
    await db.insert('fiscal_years', {
      'title': title,
      'is_active': _isActive ? 1 : 0,
    });
    if (!mounted) return;
    _titleCtrl.clear();
    widget.onSaved();
    widget.onNotify('سال مالی با موفقیت ثبت شد.');
    _titleFocusNode.requestFocus();
  }

  Future<void> _editFiscalYear(Map<String, dynamic> fy) async {
    final titleCtrl = TextEditingController(text: fy['title'].toString());
    bool isActive = (fy['is_active'] as int? ?? 0) == 1;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('ویرایش سال مالی'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان سال مالی',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: isActive,
                  title: const Text('سال مالی فعال'),
                  onChanged: (v) => setDialogState(() => isActive = v ?? false),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final db = await DatabaseService.instance.database;
                  if (isActive) {
                    await db.update('fiscal_years', {'is_active': 0});
                  }
                  await db.update(
                    'fiscal_years',
                    {
                      'title': titleCtrl.text.trim(),
                      'is_active': isActive ? 1 : 0,
                    },
                    where: 'id = ?',
                    whereArgs: [fy['id']],
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  widget.onSaved();
                  widget.onNotify('سال مالی ویرایش شد.');
                },
                child: const Text('ذخیره تغییرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: constraints.maxWidth < 500
                        ? constraints.maxWidth
                        : 400,
                    child: TextField(
                      controller: _titleCtrl,
                      focusNode: _titleFocusNode,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addFiscalYear(),
                      decoration: const InputDecoration(
                        labelText: 'عنوان سال مالی (مثلاً 1405)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v ?? true),
                      ),
                      const Text('سال فعال'),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: _addFiscalYear,
                    icon: const Icon(Icons.add),
                    label: const Text('ثبت سال مالی'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final fy = widget.items[index];
                final active = (fy['is_active'] as int? ?? 0) == 1;
                final id = fy['id'] as int;
                final label = 'سال مالی ${fy['title']}';
                return Card(
                  color: _alternatingRowColor(context, index),
                  child: ListTile(
                    leading: Icon(
                      active ? Icons.check_circle : Icons.calendar_month,
                      color: active ? Colors.green : Colors.grey,
                    ),
                    title: Text(label),
                    subtitle: Text(active ? 'فعال' : 'غیرفعال'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editFiscalYear(fy),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onDelete(id, label),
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
}

// ---------------------------------------------------------------------------
// 2. تب طرح‌ها
// ---------------------------------------------------------------------------
class _DesignTab extends StatefulWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> items;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _DesignTab({
    required this.fiscalYears,
    required this.items,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_DesignTab> createState() => _DesignTabState();
}

class _DesignTabState extends State<_DesignTab> {
  final _searchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _shortTitleCtrl = TextEditingController();
  final _codeFocusNode = FocusNode();
  final _titleFocusNode = FocusNode();
  final _fiscalYearFocusNode = FocusNode();
  int? _selectedFyId;
  int? _filterFyId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _shortTitleCtrl.dispose();
    _codeFocusNode.dispose();
    _titleFocusNode.dispose();
    _fiscalYearFocusNode.dispose();
    super.dispose();
  }

  Future<void> _addDesign() async {
    final fyId =
        _selectedFyId ??
        (widget.fiscalYears.isNotEmpty
            ? widget.fiscalYears.first['id'] as int
            : null);
    if (fyId == null) {
      _fiscalYearFocusNode.requestFocus();
      widget.onNotify('سال مالی برای تعریف طرح الزامی است.', isError: true);
      return;
    }
    if (_titleCtrl.text.trim().isEmpty) {
      _titleFocusNode.requestFocus();
      widget.onNotify('عنوان طرح الزامی است.', isError: true);
      return;
    }
    final db = await DatabaseService.instance.database;
    await db.insert('designs', {
      'fiscal_year_id': fyId,
      'code': _codeCtrl.text.trim(),
      'title': _titleCtrl.text.trim(),
      'short_title': _shortTitleCtrl.text.trim(),
    });
    if (!mounted) return;
    _codeCtrl.clear();
    _titleCtrl.clear();
    _shortTitleCtrl.clear();
    widget.onSaved();
    widget.onNotify('طرح جدید ثبت شد.');
    _codeFocusNode.requestFocus();
  }

  Future<void> _editDesign(Map<String, dynamic> d) async {
    final codeCtrl = TextEditingController(text: d['code']?.toString() ?? '');
    final titleCtrl = TextEditingController(text: d['title']?.toString() ?? '');
    final shortTitleCtrl = TextEditingController(
      text: d['short_title']?.toString() ?? '',
    );
    int? selectedFyId = d['fiscal_year_id'] as int?;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('ویرایش طرح'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: selectedFyId,
                  decoration: const InputDecoration(
                    labelText: 'سال مالی',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.fiscalYears
                      .map(
                        (fy) => DropdownMenuItem<int>(
                          value: fy['id'] as int,
                          child: Text(
                            'سال ${fy['title']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedFyId = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'کد طرح',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان طرح',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: shortTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان خلاصه برای نمایش در گوشی (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  if (selectedFyId == null || titleCtrl.text.trim().isEmpty)
                    return;
                  final db = await DatabaseService.instance.database;
                  await db.update(
                    'designs',
                    {
                      'fiscal_year_id': selectedFyId,
                      'code': codeCtrl.text.trim(),
                      'title': titleCtrl.text.trim(),
                      'short_title': shortTitleCtrl.text.trim(),
                    },
                    where: 'id = ?',
                    whereArgs: [d['id']],
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  widget.onSaved();
                  widget.onNotify('طرح ویرایش شد.');
                },
                child: const Text('ذخیره تغییرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveFyId =
        _selectedFyId ??
        (widget.fiscalYears.isNotEmpty
            ? widget.fiscalYears.first['id'] as int
            : null);
    final filteredItems = filterDefinitions(
      items: widget.items,
      query: _searchCtrl.text,
      searchFields: const ['code', 'title', 'short_title', 'fiscal_year_title'],
      fiscalYearId: _filterFyId,
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<int>(
                  focusNode: _fiscalYearFocusNode,
                  isExpanded: true,
                  value: effectiveFyId,
                  decoration: const InputDecoration(
                    labelText: 'سال مالی',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.fiscalYears
                      .map(
                        (fy) => DropdownMenuItem<int>(
                          value: fy['id'] as int,
                          child: Text(
                            'سال ${fy['title']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedFyId = v),
                ),
              ),
              SizedBox(
                width: 150,
                child: TextField(
                  controller: _codeCtrl,
                  focusNode: _codeFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'کد طرح',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _titleCtrl,
                  focusNode: _titleFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'عنوان طرح',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 250,
                child: TextField(
                  controller: _shortTitleCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addDesign(),
                  decoration: const InputDecoration(
                    labelText: 'عنوان خلاصه (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _addDesign,
                icon: const Icon(Icons.add),
                label: const Text('ثبت طرح'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DefinitionFilterBar(
            fiscalYears: widget.fiscalYears,
            designs: const [],
            projects: const [],
            showDesign: false,
            showProject: false,
            fiscalYearId: _filterFyId,
            designId: null,
            projectId: null,
            searchController: _searchCtrl,
            onFiscalYearChanged: (value) => setState(() => _filterFyId = value),
            onDesignChanged: (_) {},
            onProjectChanged: (_) {},
            onQueryChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final d = filteredItems[index];
                final id = d['id'] as int;
                final label = d['title'].toString();
                final compact = MediaQuery.sizeOf(context).width < 600;
                return Card(
                  color: _alternatingRowColor(context, index),
                  child: ListTile(
                    title: Text(
                      '${compact && (d['short_title']?.toString().isNotEmpty ?? false) ? d['short_title'] : label}'
                      '${d['code'] != null && d['code'].toString().isNotEmpty ? ' (${d['code']})' : ''}',
                    ),
                    subtitle: Text(
                      '${compact && (d['short_title']?.toString().isNotEmpty ?? false) ? '$label | ' : ''}سال مالی: ${d['fiscal_year_title']}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editDesign(d),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onDelete(id, label),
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
}

// ---------------------------------------------------------------------------
// 3. تب پروژه‌ها
// ---------------------------------------------------------------------------
class _ProjectTab extends StatefulWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> designs;
  final List<Map<String, dynamic>> items;
  final List<Map<String, dynamic>> budgetBalances;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _ProjectTab({
    required this.fiscalYears,
    required this.designs,
    required this.items,
    required this.budgetBalances,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_ProjectTab> createState() => _ProjectTabState();
}

class _ProjectTabState extends State<_ProjectTab> {
  final _searchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _shortTitleCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _methodCtrl = TextEditingController();
  final _designFocusNode = FocusNode();
  final _codeFocusNode = FocusNode();
  final _titleFocusNode = FocusNode();
  int? _selectedDesignId;
  int? _filterFyId;
  int? _filterDesignId;
  bool _isSearchExpanded = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _shortTitleCtrl.dispose();
    _typeCtrl.dispose();
    _methodCtrl.dispose();
    _designFocusNode.dispose();
    _codeFocusNode.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<bool> _addProject() async {
    final designId =
        _selectedDesignId ??
        (widget.designs.isNotEmpty ? widget.designs.first['id'] as int : null);
    if (designId == null || _titleCtrl.text.trim().isEmpty) {
      FocusScope.of(context)
          .requestFocus(designId == null ? _designFocusNode : _titleFocusNode);
      widget.onNotify('طرح والد و عنوان پروژه الزامی است.', isError: true);
      return false;
    }
    final db = await DatabaseService.instance.database;
    await db.insert('projects', {
      'design_id': designId,
      'code': _codeCtrl.text.trim(),
      'title': _titleCtrl.text.trim(),
      'short_title': _shortTitleCtrl.text.trim(),
      'project_type': _typeCtrl.text.trim(),
      'execution_method': _methodCtrl.text.trim(),
    });
    if (!mounted) return false;
    _codeCtrl.clear();
    _titleCtrl.clear();
    _shortTitleCtrl.clear();
    _typeCtrl.clear();
    _methodCtrl.clear();
    widget.onSaved();
    widget.onNotify('پروژه جدید ثبت شد.');
    _codeFocusNode.requestFocus();
    return true;
  }

  Future<void> _showAddProjectDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('افزودن پروژه جدید'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _projectFields(),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('بستن'),
            ),
            FilledButton.icon(
              onPressed: () async {
                if (await _addProject() && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('ثبت پروژه'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _projectFields() => [
    DropdownButtonFormField<int>(
      focusNode: _designFocusNode,
      isExpanded: true,
      value:
          _selectedDesignId ??
          (widget.designs.isNotEmpty
              ? widget.designs.first['id'] as int
              : null),
      decoration: const InputDecoration(
        labelText: 'طرح',
        border: OutlineInputBorder(),
      ),
      items: widget.designs
          .map(
            (design) => DropdownMenuItem<int>(
              alignment: AlignmentDirectional.centerEnd,
              value: design['id'] as int,
              child: Text(
                '${design['title']} (${design['fiscal_year_title']})',
                textAlign: TextAlign.right,
                softWrap: true,
              ),
            ),
          )
          .toList(),
      selectedItemBuilder: (context) => widget.designs
          .map(
            (design) => Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '${design['short_title']?.toString().isNotEmpty == true ? design['short_title'] : design['title']} (${design['fiscal_year_title']})',
                textAlign: TextAlign.right,
                softWrap: true,
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedDesignId = value),
    ),
    TextField(
      controller: _codeCtrl,
      focusNode: _codeFocusNode,
      decoration: const InputDecoration(
        labelText: 'کد پروژه',
        border: OutlineInputBorder(),
      ),
    ),
    TextField(
      controller: _titleCtrl,
      focusNode: _titleFocusNode,
      decoration: const InputDecoration(
        labelText: 'عنوان پروژه',
        border: OutlineInputBorder(),
      ),
    ),
    TextField(
      controller: _shortTitleCtrl,
      decoration: const InputDecoration(
        labelText: 'عنوان خلاصه (اختیاری)',
        border: OutlineInputBorder(),
      ),
    ),
    TextField(
      controller: _typeCtrl,
      decoration: const InputDecoration(
        labelText: 'نوع پروژه',
        border: OutlineInputBorder(),
      ),
    ),
    TextField(
      controller: _methodCtrl,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _addProject(),
      decoration: const InputDecoration(
        labelText: 'روش اجرا',
        border: OutlineInputBorder(),
      ),
    ),
  ].expand((field) => [field, const SizedBox(height: 12)]).toList();

  Widget _projectFilterBar({
    required bool showSearch,
    StateSetter? setDialogState,
  }) {
    void updateFilters(VoidCallback update) {
      setState(update);
      setDialogState?.call(() {});
    }

    return DefinitionFilterBar(
      fiscalYears: widget.fiscalYears,
      designs: widget.designs,
      projects: const [],
      showDesign: true,
      showProject: false,
      showSearch: showSearch,
      fiscalYearId: _filterFyId,
      designId: _filterDesignId,
      projectId: null,
      searchController: _searchCtrl,
      onFiscalYearChanged: (value) => updateFilters(() {
        _filterFyId = value;
        _filterDesignId = null;
      }),
      onDesignChanged: (value) => updateFilters(() => _filterDesignId = value),
      onProjectChanged: (_) {},
      onQueryChanged: (_) => setState(() {}),
    );
  }

  Future<void> _showProjectFilters() => showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('فیلتر پروژه‌ها'),
        content: SizedBox(
          width: 520,
          child: _projectFilterBar(
            showSearch: false,
            setDialogState: setDialogState,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _filterFyId = null;
                _filterDesignId = null;
              });
              setDialogState(() {});
            },
            child: const Text('پاک‌کردن فیلترها'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('اعمال'),
          ),
        ],
      ),
    ),
  );

  Map<String, double> _projectBudgetMetrics(int projectId) {
    final rows = widget.budgetBalances.where(
      (row) => row['project_id'] == projectId,
    );
    return {
      'allocated': rows.fold<double>(
        0,
        (sum, row) => sum + (row['total_allocated'] as num).toDouble(),
      ),
      'consumed': rows.fold<double>(
        0,
        (sum, row) => sum + (row['total_consumed'] as num).toDouble(),
      ),
      'remaining': rows.fold<double>(
        0,
        (sum, row) => sum + (row['remaining_balance'] as num).toDouble(),
      ),
    };
  }

  Future<void> _editProject(Map<String, dynamic> p) async {
    final codeCtrl = TextEditingController(text: p['code']?.toString() ?? '');
    final titleCtrl = TextEditingController(text: p['title']?.toString() ?? '');
    final shortTitleCtrl = TextEditingController(
      text: p['short_title']?.toString() ?? '',
    );
    final typeCtrl = TextEditingController(
      text: p['project_type']?.toString() ?? '',
    );
    final methodCtrl = TextEditingController(
      text: p['execution_method']?.toString() ?? '',
    );
    int? selectedDesignId = p['design_id'] as int?;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('ویرایش پروژه'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: selectedDesignId,
                    decoration: const InputDecoration(
                      labelText: 'طرح',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.designs
                        .map(
                          (d) => DropdownMenuItem<int>(
                            alignment: AlignmentDirectional.centerEnd,
                            value: d['id'] as int,
                            child: Text(
                              '${d['title']} (${d['fiscal_year_title']})',
                              textAlign: TextAlign.right,
                              softWrap: true,
                            ),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (context) => widget.designs
                        .map(
                          (d) => Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              '${d['short_title']?.toString().isNotEmpty == true ? d['short_title'] : d['title']} (${d['fiscal_year_title']})',
                              textAlign: TextAlign.right,
                              softWrap: true,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setDialogState(() => selectedDesignId = v),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'کد پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: shortTitleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان خلاصه برای نمایش در گوشی (اختیاری)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: typeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'نوع پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: methodCtrl,
                    decoration: const InputDecoration(
                      labelText: 'روش اجرا',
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
                  if (selectedDesignId == null || titleCtrl.text.trim().isEmpty)
                    return;
                  final db = await DatabaseService.instance.database;
                  await db.update(
                    'projects',
                    {
                      'design_id': selectedDesignId,
                      'code': codeCtrl.text.trim(),
                      'title': titleCtrl.text.trim(),
                      'short_title': shortTitleCtrl.text.trim(),
                      'project_type': typeCtrl.text.trim(),
                      'execution_method': methodCtrl.text.trim(),
                    },
                    where: 'id = ?',
                    whereArgs: [p['id']],
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  widget.onSaved();
                  widget.onNotify('پروژه ویرایش شد.');
                },
                child: const Text('ذخیره تغییرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDesignId =
        _selectedDesignId ??
        (widget.designs.isNotEmpty ? widget.designs.first['id'] as int : null);
    final filteredItems = filterDefinitions(
      items: widget.items,
      query: _searchCtrl.text,
      searchFields: const [
        'code',
        'title',
        'short_title',
        'project_type',
        'execution_method',
        'design_title',
        'fiscal_year_title',
      ],
      fiscalYearId: _filterFyId,
      designId: _filterDesignId,
    );
    final designPositions = consecutiveGroupPositions(
      filteredItems,
      (item) => item['design_id'],
    );

    final compact = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.all(compact ? 8 : 16),
      child: Column(
        children: [
          if (compact)
            _buildCompactActions()
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 380,
                  child: DropdownButtonFormField<int>(
                    focusNode: _designFocusNode,
                    isExpanded: true,
                    value: effectiveDesignId,
                    decoration: const InputDecoration(
                      labelText: 'طرح',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.designs
                        .map(
                          (d) => DropdownMenuItem<int>(
                            alignment: AlignmentDirectional.centerEnd,
                            value: d['id'] as int,
                            child: Text(
                              '${d['title']} (${d['fiscal_year_title']})',
                              textAlign: TextAlign.right,
                              softWrap: true,
                            ),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (context) => widget.designs
                        .map(
                          (d) => Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              '${d['short_title']?.toString().isNotEmpty == true ? d['short_title'] : d['title']} (${d['fiscal_year_title']})',
                              textAlign: TextAlign.right,
                              softWrap: true,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDesignId = v),
                  ),
                ),
                SizedBox(
                  width: 130,
                  child: TextField(
                    controller: _codeCtrl,
                    focusNode: _codeFocusNode,
                    decoration: const InputDecoration(
                      labelText: 'کد پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _titleCtrl,
                    focusNode: _titleFocusNode,
                    decoration: const InputDecoration(
                      labelText: 'عنوان پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _shortTitleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'عنوان خلاصه (اختیاری)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _typeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'نوع پروژه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _methodCtrl,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addProject(),
                    decoration: const InputDecoration(
                      labelText: 'روش اجرا',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _addProject(),
                  icon: const Icon(Icons.add),
                  label: const Text('ثبت پروژه'),
                ),
              ],
            ),
          if (compact && _isSearchExpanded) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'جستجو در فهرست',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'بستن جستجو',
                  onPressed: () => setState(() {
                    _isSearchExpanded = false;
                    _searchCtrl.clear();
                  }),
                  icon: const Icon(Icons.close),
                ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
          if (!compact) ...[
            const SizedBox(height: 16),
            _projectFilterBar(showSearch: true),
          ],
          const SizedBox(height: 8),
          Expanded(child: _buildProjectList(filteredItems, designPositions)),
        ],
      ),
    );
  }

  Widget _buildCompactActions() {
    final activeFilters =
        (_filterFyId == null ? 0 : 1) + (_filterDesignId == null ? 0 : 1);
    return Row(
      children: [
        IconButton(
          tooltip: 'افزودن پروژه',
          onPressed: _showAddProjectDialog,
          icon: const Icon(Icons.add_circle_outline),
        ),
        Badge(
          isLabelVisible: activeFilters > 0,
          label: Text('$activeFilters'),
          child: IconButton(
            tooltip: 'فیلتر پروژه‌ها',
            onPressed: _showProjectFilters,
            icon: const Icon(Icons.filter_list),
          ),
        ),
        IconButton(
          tooltip: _isSearchExpanded ? 'بستن جستجو' : 'جستجو',
          onPressed: () => setState(() {
            _isSearchExpanded = !_isSearchExpanded;
            if (!_isSearchExpanded) _searchCtrl.clear();
          }),
          icon: Icon(_isSearchExpanded ? Icons.close : Icons.search),
        ),
        const Spacer(),
        Text('پروژه‌ها', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  Widget _buildProjectList(
    List<Map<String, dynamic>> projects,
    List<ListGroupPosition> designPositions,
  ) {
    final numberFormat = intl.NumberFormat('#,###');
    return ListView.builder(
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        final id = project['id'] as int;
        final title = project['title'].toString();
        final shortTitle = project['short_title']?.toString();
        final compact = MediaQuery.sizeOf(context).width < 600;
        final metrics = _projectBudgetMetrics(id);
        final rowColor = _alternatingRowColor(
          context,
          designPositions[index].groupIndex,
        );
        return AlternatingBorderCard(
          color: rowColor,
          borderColor: alternatingBorderColor(
            context,
            index,
            backgroundColor: rowColor,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${compact && (shortTitle?.isNotEmpty ?? false) ? shortTitle : title}'
                        '${project['code'] != null && project['code'].toString().isNotEmpty ? ' (${project['code']})' : ''}',
                        softWrap: true,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'ویرایش',
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _editProject(project),
                    ),
                    IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => widget.onDelete(id, title),
                    ),
                  ],
                ),
                if (compact && (shortTitle?.isNotEmpty ?? false))
                  _projectDetailRow('عنوان کامل', title),
                _projectDetailRow('طرح', project['design_title']),
                _projectDetailRow('سال مالی', project['fiscal_year_title']),
                _projectDetailRow('نوع پروژه', project['project_type']),
                _projectDetailRow('روش اجرا', project['execution_method']),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    _projectAmount(
                      'تخصیص کل',
                      metrics['allocated']!,
                      Colors.indigo,
                      numberFormat,
                    ),
                    _projectAmount(
                      'مصرف شده',
                      metrics['consumed']!,
                      Colors.deepOrange,
                      numberFormat,
                    ),
                    _projectAmount(
                      'باقیمانده',
                      metrics['remaining']!,
                      metrics['remaining']! < 0
                          ? Colors.red
                          : Colors.green.shade700,
                      numberFormat,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _projectDetailRow(String label, Object? value) {
    final text = value?.toString().trim();
    final displayText = text == null || text.isEmpty ? '-' : text;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              displayText,
              softWrap: true,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectAmount(
    String label,
    double amount,
    Color color,
    intl.NumberFormat numberFormat,
  ) => Text.rich(
    TextSpan(
      text: '$label: ',
      style: TextStyle(color: color),
      children: [
        TextSpan(
          text: '${numberFormat.format(amount)} ریال',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// 4. تب منابع مالی
// ---------------------------------------------------------------------------
class _ResourceTab extends StatefulWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> designs;
  final List<Map<String, dynamic>> projects;
  final List<Map<String, dynamic>> assignments;
  final List<Map<String, dynamic>> items;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _ResourceTab({
    required this.fiscalYears,
    required this.designs,
    required this.projects,
    required this.assignments,
    required this.items,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_ResourceTab> createState() => _ResourceTabState();
}

class _ResourceTabState extends State<_ResourceTab> {
  final _searchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _shortTitleCtrl = TextEditingController();
  final _codeFocusNode = FocusNode();
  final _titleFocusNode = FocusNode();
  int? _filterFyId;
  int? _filterDesignId;
  int? _filterProjectId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _shortTitleCtrl.dispose();
    _codeFocusNode.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _addResource() async {
    if (_titleCtrl.text.trim().isEmpty) {
      _titleFocusNode.requestFocus();
      widget.onNotify('عنوان منبع مالی را وارد کنید.', isError: true);
      return;
    }
    final db = await DatabaseService.instance.database;
    await db.insert('resources', {
      'code': _codeCtrl.text.trim(),
      'title': _titleCtrl.text.trim(),
      'short_title': _shortTitleCtrl.text.trim(),
    });
    if (!mounted) return;
    _codeCtrl.clear();
    _titleCtrl.clear();
    _shortTitleCtrl.clear();
    widget.onSaved();
    widget.onNotify('منبع مالی ثبت شد.');
    _codeFocusNode.requestFocus();
  }

  Future<void> _editResource(Map<String, dynamic> r) async {
    final codeCtrl = TextEditingController(text: r['code']?.toString() ?? '');
    final titleCtrl = TextEditingController(text: r['title']?.toString() ?? '');
    final shortTitleCtrl = TextEditingController(
      text: r['short_title']?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('ویرایش منبع مالی'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'کد منبع',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'عنوان منبع مالی',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: shortTitleCtrl,
                decoration: const InputDecoration(
                  labelText: 'عنوان خلاصه برای نمایش در گوشی (اختیاری)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final db = await DatabaseService.instance.database;
                await db.update(
                  'resources',
                  {
                    'code': codeCtrl.text.trim(),
                    'title': titleCtrl.text.trim(),
                    'short_title': shortTitleCtrl.text.trim(),
                  },
                  where: 'id = ?',
                  whereArgs: [r['id']],
                );
                if (ctx.mounted) Navigator.pop(ctx);
                widget.onSaved();
                widget.onNotify('منبع مالی ویرایش شد.');
              },
              child: const Text('ذخیره تغییرات'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = filterDefinitions(
      items: widget.items,
      query: _searchCtrl.text,
      searchFields: const ['code', 'title', 'short_title'],
      fiscalYearId: _filterFyId,
      designId: _filterDesignId,
      projectId: _filterProjectId,
      assignments: widget.assignments,
      assignmentEntityField: 'resource_id',
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 150,
                child: TextField(
                  controller: _codeCtrl,
                  focusNode: _codeFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'کد منبع',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _titleCtrl,
                  focusNode: _titleFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'عنوان منبع مالی',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _shortTitleCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addResource(),
                  decoration: const InputDecoration(
                    labelText: 'عنوان خلاصه (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _addResource,
                icon: const Icon(Icons.add),
                label: const Text('ثبت منبع'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DefinitionFilterBar(
            fiscalYears: widget.fiscalYears,
            designs: widget.designs,
            projects: widget.projects,
            showDesign: true,
            showProject: true,
            fiscalYearId: _filterFyId,
            designId: _filterDesignId,
            projectId: _filterProjectId,
            searchController: _searchCtrl,
            onFiscalYearChanged: (value) => setState(() {
              _filterFyId = value;
              _filterDesignId = null;
              _filterProjectId = null;
            }),
            onDesignChanged: (value) => setState(() {
              _filterDesignId = value;
              _filterProjectId = null;
            }),
            onProjectChanged: (value) => setState(() => _filterProjectId = value),
            onQueryChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final r = filteredItems[index];
                final id = r['id'] as int;
                final label = r['title'].toString();
                final compact = MediaQuery.sizeOf(context).width < 600;
                return Card(
                  color: _alternatingRowColor(context, index),
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet),
                    title: Text(
                      compact &&
                              (r['short_title']?.toString().isNotEmpty ?? false)
                          ? r['short_title'].toString()
                          : label,
                    ),
                    subtitle: Text(
                      '${compact && (r['short_title']?.toString().isNotEmpty ?? false) ? '$label | ' : ''}کد: ${r['code'] ?? '-'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editResource(r),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onDelete(id, label),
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
}

// ---------------------------------------------------------------------------
// 5. تب فصل‌ها
// ---------------------------------------------------------------------------
class _FaslTab extends StatefulWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> assignments;
  final List<Map<String, dynamic>> resources;
  final List<Map<String, dynamic>> items;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _FaslTab({
    required this.fiscalYears,
    required this.assignments,
    required this.resources,
    required this.items,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_FaslTab> createState() => _FaslTabState();
}

class _FaslTabState extends State<_FaslTab> {
  final _searchCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _shortTitleCtrl = TextEditingController();
  final _codeFocusNode = FocusNode();
  final _titleFocusNode = FocusNode();
  int? _selectedResourceId;
  int? _filterFyId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _codeCtrl.dispose();
    _titleCtrl.dispose();
    _shortTitleCtrl.dispose();
    _codeFocusNode.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _addFasl() async {
    if (_titleCtrl.text.trim().isEmpty) {
      _titleFocusNode.requestFocus();
      widget.onNotify('عنوان فصل را وارد کنید.', isError: true);
      return;
    }
    final db = await DatabaseService.instance.database;
    await db.insert('fasls', {
      'resource_id': _selectedResourceId,
      'code': _codeCtrl.text.trim(),
      'title': _titleCtrl.text.trim(),
      'short_title': _shortTitleCtrl.text.trim(),
    });
    if (!mounted) return;
    _codeCtrl.clear();
    _titleCtrl.clear();
    _shortTitleCtrl.clear();
    widget.onSaved();
    widget.onNotify('فصل جدید ثبت شد.');
    _codeFocusNode.requestFocus();
  }

  Future<void> _editFasl(Map<String, dynamic> f) async {
    final codeCtrl = TextEditingController(text: f['code']?.toString() ?? '');
    final titleCtrl = TextEditingController(text: f['title']?.toString() ?? '');
    final shortTitleCtrl = TextEditingController(
      text: f['short_title']?.toString() ?? '',
    );
    int? selectedResourceId = f['resource_id'] as int?;

    await showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('ویرایش فصل'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int?>(
                  isExpanded: true,
                  value: selectedResourceId,
                  decoration: const InputDecoration(
                    labelText: 'منبع مرتبط (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text(
                        'عمومی / همه منابع',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ...widget.resources.map(
                      (r) => DropdownMenuItem<int?>(
                        value: r['id'] as int,
                        child: Text(
                          MediaQuery.sizeOf(context).width < 600 &&
                                  (r['short_title']?.toString().isNotEmpty ??
                                      false)
                              ? r['short_title'].toString()
                              : r['title'].toString(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedResourceId = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'کد فصل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان فصل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: shortTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان خلاصه برای نمایش در گوشی (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final db = await DatabaseService.instance.database;
                  await db.update(
                    'fasls',
                    {
                      'resource_id': selectedResourceId,
                      'code': codeCtrl.text.trim(),
                      'title': titleCtrl.text.trim(),
                      'short_title': shortTitleCtrl.text.trim(),
                    },
                    where: 'id = ?',
                    whereArgs: [f['id']],
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  widget.onSaved();
                  widget.onNotify('فصل ویرایش شد.');
                },
                child: const Text('ذخیره تغییرات'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = filterDefinitions(
      items: widget.items,
      query: _searchCtrl.text,
      searchFields: const [
        'code',
        'title',
        'short_title',
        'resource_title',
      ],
      fiscalYearId: _filterFyId,
      assignments: widget.assignments,
      assignmentEntityField: 'fasl_id',
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<int?>(
                  isExpanded: true,
                  value: _selectedResourceId,
                  decoration: const InputDecoration(
                    labelText: 'منبع مرتبط (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('عمومی / همه منابع'),
                    ),
                    ...widget.resources.map(
                      (r) => DropdownMenuItem<int?>(
                        value: r['id'] as int,
                        child: Text(
                          MediaQuery.sizeOf(context).width < 600 &&
                                  (r['short_title']?.toString().isNotEmpty ??
                                      false)
                              ? r['short_title'].toString()
                              : r['title'].toString(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedResourceId = v),
                ),
              ),
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _codeCtrl,
                  focusNode: _codeFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'کد فصل',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _titleCtrl,
                  focusNode: _titleFocusNode,
                  decoration: const InputDecoration(
                    labelText: 'عنوان فصل (مثلاً فصل اول)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _shortTitleCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addFasl(),
                  decoration: const InputDecoration(
                    labelText: 'عنوان خلاصه (اختیاری)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _addFasl,
                icon: const Icon(Icons.add),
                label: const Text('ثبت فصل'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DefinitionFilterBar(
            fiscalYears: widget.fiscalYears,
            designs: const [],
            projects: const [],
            showDesign: false,
            showProject: false,
            fiscalYearId: _filterFyId,
            designId: null,
            projectId: null,
            searchController: _searchCtrl,
            onFiscalYearChanged: (value) => setState(() => _filterFyId = value),
            onDesignChanged: (_) {},
            onProjectChanged: (_) {},
            onQueryChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final f = filteredItems[index];
                final id = f['id'] as int;
                final label = f['title'].toString();
                final compact = MediaQuery.sizeOf(context).width < 600;
                return Card(
                  color: _alternatingRowColor(context, index),
                  child: ListTile(
                    leading: const Icon(Icons.folder_copy),
                    title: Text(
                      '${compact && (f['short_title']?.toString().isNotEmpty ?? false) ? f['short_title'] : label}'
                      '${f['code'] != null && f['code'].toString().isNotEmpty ? ' (${f['code']})' : ''}',
                    ),
                    subtitle: Text(
                      '${compact && (f['short_title']?.toString().isNotEmpty ?? false) ? '$label | ' : ''}منبع: ${f['resource_title'] ?? 'عمومی / همه منابع'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editFasl(f),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onDelete(id, label),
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
}

class _PaymentTypeTab extends StatefulWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> assignments;
  final List<Map<String, dynamic>> items;
  final VoidCallback onSaved;
  final void Function(String, {bool isError}) onNotify;
  final void Function(int id, String label) onDelete;

  const _PaymentTypeTab({
    required this.fiscalYears,
    required this.assignments,
    required this.items,
    required this.onSaved,
    required this.onNotify,
    required this.onDelete,
  });

  @override
  State<_PaymentTypeTab> createState() => _PaymentTypeTabState();
}

class _PaymentTypeTabState extends State<_PaymentTypeTab> {
  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _titleFocusNode = FocusNode();
  int? _filterFyId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _addPaymentType() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      _titleFocusNode.requestFocus();
      widget.onNotify(
        'عنوان نوع اعتبار / روش پرداخت را وارد کنید.',
        isError: true,
      );
      return;
    }

    final db = await DatabaseService.instance.database;
    await db.insert('payment_types', {'title': title});
    if (!mounted) return;
    _titleCtrl.clear();
    widget.onSaved();
    widget.onNotify('نوع اعتبار / روش پرداخت ثبت شد.');
    _titleFocusNode.requestFocus();
  }

  Future<void> _editPaymentType(Map<String, dynamic> item) async {
    final titleCtrl = TextEditingController(text: item['title'].toString());
    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('ویرایش نوع اعتبار / روش پرداخت'),
          content: TextField(
            controller: titleCtrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'عنوان',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;

                final db = await DatabaseService.instance.database;
                await db.update(
                  'payment_types',
                  {'title': title},
                  where: 'id = ?',
                  whereArgs: [item['id']],
                );
                if (ctx.mounted) Navigator.pop(ctx);
                widget.onSaved();
                widget.onNotify('نوع اعتبار / روش پرداخت ویرایش شد.');
              },
              child: const Text('ذخیره تغییرات'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = filterDefinitions(
      items: widget.items,
      query: _searchCtrl.text,
      searchFields: const ['title'],
      fiscalYearId: _filterFyId,
      assignments: widget.assignments,
      assignmentEntityField: 'payment_type_id',
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: constraints.maxWidth < 500
                      ? constraints.maxWidth
                      : 400,
                  child: TextField(
                    controller: _titleCtrl,
                    focusNode: _titleFocusNode,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addPaymentType(),
                    decoration: const InputDecoration(
                      labelText: 'نوع اعتبار / روش پرداخت',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addPaymentType,
                  icon: const Icon(Icons.add),
                  label: const Text('ثبت'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DefinitionFilterBar(
            fiscalYears: widget.fiscalYears,
            designs: const [],
            projects: const [],
            showDesign: false,
            showProject: false,
            fiscalYearId: _filterFyId,
            designId: null,
            projectId: null,
            searchController: _searchCtrl,
            onFiscalYearChanged: (value) => setState(() => _filterFyId = value),
            onDesignChanged: (_) {},
            onProjectChanged: (_) {},
            onQueryChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                final id = item['id'] as int;
                final title = item['title'].toString();
                return Card(
                  color: _alternatingRowColor(context, index),
                  child: ListTile(
                    leading: const Icon(Icons.payments),
                    title: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'ویرایش',
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editPaymentType(item),
                        ),
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onDelete(id, title),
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
}
