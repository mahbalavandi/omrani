import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/utils/list_group_positions.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/backup_restore_dialog.dart';
import 'package:tankhah/features/reports/utils/budget_report_filters.dart';
import 'package:tankhah/features/reports/screens/budget_report_pdf_service.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _amountFormat = intl.NumberFormat('#,###');
  List<Map<String, dynamic>> _budgetRows = [];
  List<Map<String, dynamic>> _designFilterRows = [];
  List<Map<String, dynamic>> _projectFilterRows = [];
  List<Map<String, dynamic>> _assignmentFilterRows = [];
  List<Map<String, dynamic>> _workItemBudgetLinks = [];
  List<Map<String, dynamic>> _workItems = [];
  int? _activeFiscalYearId;
  String? _activeFiscalYearTitle;
  int? _designId;
  int? _projectId;
  int? _resourceId;
  int? _faslId;
  int? _paymentTypeId;
  bool _loading = true;
  String? _error;

  Map<String, int?> get _selectedBudgetFilters => {
    'design': _designId,
    'project': _projectId,
    'resource': _resourceId,
    'fasl': _faslId,
    'paymentType': _paymentTypeId,
  };

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> refreshData() => _loadReports();

  Future<void> _loadReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = DatabaseService.instance;
      final results = await Future.wait([
        service.getBudgetReportRows(),
        service.getWorkItems(),
        service.getAppSettings(),
        service.getFiscalYears(),
        service.getWorkItemBudgetLinks(),
        service.getReportFilterData(),
      ]);
      if (!mounted) return;
      setState(() {
        _budgetRows = (results[0] as List).cast<Map<String, dynamic>>();
        _workItems = (results[1] as List).cast<Map<String, dynamic>>();
        final settings = results[2] as Map<String, String>;
        final fiscalYears = (results[3] as List).cast<Map<String, dynamic>>();
        final activeYear = fiscalYears.where(
          (year) => year['is_active'] == 1,
        );
        _activeFiscalYearId = activeYear.isEmpty
            ? null
            : activeYear.first['id'] as int;
        _activeFiscalYearTitle = activeYear.isEmpty
            ? null
            : activeYear.first['title'].toString();
        _workItemBudgetLinks = (results[4] as List)
            .cast<Map<String, dynamic>>();
        final filterData = results[5] as Map<String, List<Map<String, dynamic>>>;
        _designFilterRows = filterData['designs']!;
        _projectFilterRows = filterData['projects']!;
        _assignmentFilterRows = filterData['assignments']!;
        _designId = int.tryParse(settings['report.filter.design_id'] ?? '');
        _projectId = int.tryParse(settings['report.filter.project_id'] ?? '');
        _resourceId = int.tryParse(settings['report.filter.resource_id'] ?? '');
        _faslId = int.tryParse(settings['report.filter.fasl_id'] ?? '');
        _paymentTypeId = int.tryParse(
          settings['report.filter.payment_type_id'] ?? '',
        );
        _normalizeFilterSelections();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _saveFilters() async {
    final service = DatabaseService.instance;
    final settings = await service.getAppSettings();
    await service.saveAppSettings({
      ...settings,
      'report.filter.fiscal_year_id': '',
      'report.filter.design_id': _designId?.toString() ?? '',
      'report.filter.project_id': _projectId?.toString() ?? '',
      'report.filter.resource_id': _resourceId?.toString() ?? '',
      'report.filter.fasl_id': _faslId?.toString() ?? '',
      'report.filter.payment_type_id': _paymentTypeId?.toString() ?? '',
    });
  }

  List<Map<String, dynamic>> _rowsForFilter(String filterKey) =>
      BudgetReportFilters.optionSourceRows(
        rows: switch (filterKey) {
          'design' => _designFilterRows,
          'project' => _projectFilterRows,
          _ => _assignmentFilterRows,
        },
        activeFiscalYearId: _activeFiscalYearId,
        filterKey: filterKey,
        selectedFilters: _selectedBudgetFilters,
      );

  void _normalizeFilterSelections() {
    bool hasOption(String key, String idKey, int? value) {
      return value == null ||
          _rowsForFilter(key).any((row) => row[idKey] == value);
    }

    if (!hasOption('design', 'design_id', _designId)) _designId = null;
    if (!hasOption('project', 'project_id', _projectId)) _projectId = null;
    if (!hasOption('resource', 'resource_id', _resourceId)) _resourceId = null;
    if (!hasOption('fasl', 'fasl_id', _faslId)) _faslId = null;
    if (!hasOption('paymentType', 'payment_type_id', _paymentTypeId)) {
      _paymentTypeId = null;
    }
  }

  void _changeFilter(String key, int? value) {
    final filters = BudgetReportFilters.afterChange(
      selectedFilters: _selectedBudgetFilters,
      filterKey: key,
      value: value,
    );
    setState(() {
      _designId = filters['design'];
      _projectId = filters['project'];
      _resourceId = filters['resource'];
      _faslId = filters['fasl'];
      _paymentTypeId = filters['paymentType'];
    });
    _saveFilters();
  }

  List<Map<String, dynamic>> get _filteredBudgetRows =>
      BudgetReportFilters.filteredBudgetRows(
        rows: _budgetRows,
        activeFiscalYearId: _activeFiscalYearId,
        selectedFilters: _selectedBudgetFilters,
      );

  Widget _filter(
    String label,
    String idKey,
    String labelKey,
    String filterKey,
    int? value,
    ValueChanged<int?> onChanged, {
    String? shortLabelKey,
  }) {
    final options = BudgetReportFilters.optionsForFilter(
      rows: switch (filterKey) {
        'design' => _designFilterRows,
        'project' => _projectFilterRows,
        _ => _assignmentFilterRows,
      },
      activeFiscalYearId: _activeFiscalYearId,
      filterKey: filterKey,
      idKey: idKey,
      titleKey: labelKey,
      shortTitleKey: shortLabelKey,
      selectedFilters: _selectedBudgetFilters,
    );
    return SizedBox(
      width: 205,
      child: SearchableDropdownFormField<int>(
        labelText: label,
        value: value ?? -1,
        options: [
          const SearchableDropdownOption<int>(value: -1, title: 'همه'),
          ...options.map(
            (option) => SearchableDropdownOption<int>(
              value: option['id'] as int,
              title: option['title'].toString(),
              subtitle:
                  option['shortTitle'].toString().isEmpty
                      ? null
                      : 'خلاصه: ${option['shortTitle']}',
            ),
          ),
        ],
        onChanged: (selected) => onChanged(selected == -1 ? null : selected),
        validator: (_) => null,
      ),
    );
  }

  double _total(String key, Iterable<Map<String, dynamic>> rows) {
    return rows.fold<double>(
      0,
      (sum, row) => sum + (row[key] as num).toDouble(),
    );
  }

  Widget _summaryCards(BuildContext context, List<(String, double)> values) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (label, amount) in values)
          SizedBox(
            width: 190,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label),
                    const SizedBox(height: 4),
                    Text(
                      '${_amountFormat.format(amount)} ریال',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Map<String, dynamic>> get _filteredWorkItems {
    return BudgetReportFilters.filteredWorkItems(
      workItems: _workItems,
      budgetLinks: _workItemBudgetLinks,
      activeFiscalYearId: _activeFiscalYearId,
      selectedFilters: _selectedBudgetFilters,
    );
  }

  Widget _buildReportFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _activeFiscalYearTitle == null
              ? 'سال مالی فعالی تعیین نشده است.'
              : 'سال مالی فعال: $_activeFiscalYearTitle',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _filter(
              'طرح',
              'design_id',
              'design_title',
              'design',
              _designId,
              (value) => _changeFilter('design', value),
              shortLabelKey: 'design_short_title',
            ),
            _filter(
              'پروژه',
              'project_id',
              'project_title',
              'project',
              _projectId,
              (value) => _changeFilter('project', value),
              shortLabelKey: 'project_short_title',
            ),
            _filter(
              'منبع مالی',
              'resource_id',
              'resource_title',
              'resource',
              _resourceId,
              (value) => _changeFilter('resource', value),
              shortLabelKey: 'resource_short_title',
            ),
            _filter(
              'فصل',
              'fasl_id',
              'fasl_title',
              'fasl',
              _faslId,
              (value) => _changeFilter('fasl', value),
              shortLabelKey: 'fasl_short_title',
            ),
            _filter(
              'نوع اعتبار / روش پرداخت',
              'payment_type_id',
              'payment_type_title',
              'paymentType',
              _paymentTypeId,
              (value) => _changeFilter('paymentType', value),
            ),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _designId = null;
                  _projectId = null;
                  _resourceId = null;
                  _faslId = null;
                  _paymentTypeId = null;
                });
                _saveFilters();
              },
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('پاک‌کردن فیلترها'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBudgetReport() {
    final rows = _filteredBudgetRows;
    final designPositions = consecutiveGroupPositions(
      rows,
      (row) => row['design_id'],
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildReportFilters(),
              const SizedBox(height: 8),
              _summaryCards(context, [
                ('تخصیص‌یافته', _total('total_allocated', rows)),
                ('مصرف‌شده', _total('total_consumed', rows)),
                ('مانده', _total('remaining_balance', rows)),
              ]),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child:
              rows.isEmpty
                  ? const Center(
                    child: Text('برای فیلترهای انتخاب‌شده گزارشی وجود ندارد.'),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      final remaining =
                          (row['remaining_balance'] as num).toDouble();
                      return AlternatingBorderCard(
                        color: _alternatingRowColor(context, index),
                        borderColor: alternatingBorderColor(
                          context,
                          designPositions[index].itemIndex,
                        ),
                        child: ListTile(
                          title: Text(
                            '${row['project_title']}'
                            '${row['project_code'] == null || row['project_code'].toString().isEmpty ? '' : ' (${row['project_code']})'}',
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سال مالی: ${row['fiscal_year_title']} | طرح: ${row['design_title']}',
                                ),
                                Text(
                                  'منبع: ${row['resource_title']} | فصل: ${row['fasl_title']} | نوع پرداخت: ${row['payment_type_title']}',
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'تخصیص: ${_amountFormat.format(row['total_allocated'])}',
                                    ),
                                    Text(
                                      'مصرف: ${_amountFormat.format(row['total_consumed'])}',
                                    ),
                                    Text(
                                      'مانده: ${_amountFormat.format(remaining)}',
                                      style: TextStyle(
                                        color:
                                            remaining < 0
                                                ? Colors.red.shade700
                                                : Colors.green.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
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
    );
  }

  Widget _buildWorkItemReport(BuildContext context) {
    final workItems = _filteredWorkItems;
    final total = _total('total_amount', workItems);
    final paid = _total('paid_amount', workItems);
    final remaining = _total('remaining_amount', workItems);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildReportFilters(),
              const SizedBox(height: 8),
              _summaryCards(context, [
                ('مبلغ تعهدها', total),
                ('پرداخت‌شده', paid),
                ('مانده پرداخت', remaining),
              ]),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child:
              workItems.isEmpty
                  ? const Center(
                    child: Text('برای فیلترهای انتخاب‌شده تعهدی پیدا نشد.'),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: workItems.length,
                    itemBuilder: (context, index) {
                      final item = workItems[index];
                      final openAmount =
                          (item['remaining_amount'] as num).toDouble();
                      return AlternatingBorderCard(
                        color: _alternatingRowColor(context, index),
                        borderColor: alternatingBorderColor(context, index),
                        child: ListTile(
                          title: Text(item['title'].toString()),
                          subtitle: Text(
                            'ذینفع: ${item['person_name']} | مبلغ کل: ${_amountFormat.format(item['total_amount'])} | پرداخت‌شده: ${_amountFormat.format(item['paid_amount'])} | مانده: ${_amountFormat.format(openAmount)} ریال',
                          ),
                          isThreeLine: true,
                          leading: Icon(
                            openAmount > 0
                                ? Icons.pending_actions
                                : Icons.check_circle_outline,
                            color:
                                openAmount > 0 ? Colors.orange : Colors.green,
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }

  Color _alternatingRowColor(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    return index.isEven
        ? colors.surfaceContainerLow
        : colors.surfaceContainerHighest;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('گزارش مانده منابع و تعهدات'),
            actions: [
              IconButton(
                tooltip: 'به‌روزرسانی گزارش',
                onPressed: _loadReports,
                icon: const Icon(Icons.refresh),
              ),
              PopupMenuButton<PdfOutputAction>(
                tooltip: 'چاپ یا اشتراک‌گذاری گزارش PDF',
                onSelected:
                    _loading
                        ? null
                        : (action) async {
                            try {
                              final settings = await DatabaseService.instance
                                  .getAppSettings();
                              await BudgetReportPdfService.printReport(
                                action: action,
                                rows: _filteredBudgetRows,
                                settings: settings,
                              );
                            } catch (error) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تولید PDF گزارش ناموفق بود: $error',
                                  ),
                                  backgroundColor: Colors.red.shade700,
                                ),
                              );
                            }
                          },
                itemBuilder:
                    (_) => const [
                      PopupMenuItem(
                        value: PdfOutputAction.print,
                        child: Text('چاپ مستقیم'),
                      ),
                      PopupMenuItem(
                        value: PdfOutputAction.share,
                        child: Text('اشتراک‌گذاری'),
                      ),
                    ],
                icon: const Icon(Icons.picture_as_pdf_outlined),
              ),
              if (MediaQuery.sizeOf(context).width <= 850)
                BackupRestoreAction(onDatabaseRestored: _loadReports),
            ],
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(icon: Icon(Icons.account_balance), text: 'مانده بودجه'),
                Tab(
                  icon: Icon(Icons.pending_actions),
                  text: 'تعهدات و پرداخت‌ها',
                ),
              ],
            ),
          ),
          body:
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(child: Text('بارگذاری گزارش‌ها ناموفق بود: $_error'))
                  : TabBarView(
                    children: [
                      _buildBudgetReport(),
                      _buildWorkItemReport(context),
                    ],
                  ),
        ),
      ),
    );
  }
}
