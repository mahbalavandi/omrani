import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tankhah/core/database/database_service.dart';
import 'package:tankhah/core/utils/pdf_export.dart';
import 'package:tankhah/core/utils/list_group_positions.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/core/widgets/backup_restore_dialog.dart';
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
  List<Map<String, dynamic>> _workItems = [];
  int? _fiscalYearId;
  int? _designId;
  int? _projectId;
  int? _resourceId;
  int? _faslId;
  int? _paymentTypeId;
  bool _loading = true;
  String? _error;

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
      ]);
      if (!mounted) return;
      setState(() {
        _budgetRows = (results[0] as List).cast<Map<String, dynamic>>();
        _workItems = (results[1] as List).cast<Map<String, dynamic>>();
        final settings = results[2] as Map<String, String>;
        _fiscalYearId = int.tryParse(
          settings['report.filter.fiscal_year_id'] ?? '',
        );
        _designId = int.tryParse(settings['report.filter.design_id'] ?? '');
        _projectId = int.tryParse(settings['report.filter.project_id'] ?? '');
        _resourceId = int.tryParse(settings['report.filter.resource_id'] ?? '');
        _faslId = int.tryParse(settings['report.filter.fasl_id'] ?? '');
        _paymentTypeId = int.tryParse(
          settings['report.filter.payment_type_id'] ?? '',
        );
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
      'report.filter.fiscal_year_id': _fiscalYearId?.toString() ?? '',
      'report.filter.design_id': _designId?.toString() ?? '',
      'report.filter.project_id': _projectId?.toString() ?? '',
      'report.filter.resource_id': _resourceId?.toString() ?? '',
      'report.filter.fasl_id': _faslId?.toString() ?? '',
      'report.filter.payment_type_id': _paymentTypeId?.toString() ?? '',
    });
  }

  List<Map<String, dynamic>> get _filteredBudgetRows =>
      _budgetRows.where((row) {
        return (_fiscalYearId == null ||
                row['fiscal_year_id'] == _fiscalYearId) &&
            (_designId == null || row['design_id'] == _designId) &&
            (_projectId == null || row['project_id'] == _projectId) &&
            (_resourceId == null || row['resource_id'] == _resourceId) &&
            (_faslId == null || row['fasl_id'] == _faslId) &&
            (_paymentTypeId == null ||
                row['payment_type_id'] == _paymentTypeId);
      }).toList();

  List<Map<String, dynamic>> _options(
    String idKey,
    String labelKey, [
    String? shortLabelKey,
  ]) {
    final options = <int, Map<String, String>>{};
    for (final row in _budgetRows) {
      final id = row[idKey] as int?;
      if (id != null) {
        options[id] = {
          'title': row[labelKey]?.toString() ?? '',
          'shortTitle': row[shortLabelKey]?.toString() ?? '',
        };
      }
    }
    return options.entries
        .map(
          (entry) => {
            'id': entry.key,
            'title': entry.value['title']!,
            'shortTitle': entry.value['shortTitle']!,
          },
        )
        .toList()
      ..sort((a, b) => a['title'].toString().compareTo(b['title'].toString()));
  }

  Widget _filter(
    String label,
    String idKey,
    String labelKey,
    int? value,
    ValueChanged<int?> onChanged, [
    String? shortLabelKey,
  ]) {
    final options = _options(idKey, labelKey, shortLabelKey);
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
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _filter(
                    'سال مالی',
                    'fiscal_year_id',
                    'fiscal_year_title',
                    _fiscalYearId,
                    (value) {
                      setState(() => _fiscalYearId = value);
                      _saveFilters();
                    },
                  ),
                  _filter('طرح', 'design_id', 'design_title', _designId, (
                    value,
                  ) {
                    setState(() => _designId = value);
                    _saveFilters();
                  }, 'design_short_title'),
                  _filter(
                    'پروژه',
                    'project_id',
                    'project_title',
                    _projectId,
                    (value) {
                      setState(() => _projectId = value);
                      _saveFilters();
                    },
                    'project_short_title',
                  ),
                  _filter(
                    'منبع مالی',
                    'resource_id',
                    'resource_title',
                    _resourceId,
                    (value) {
                      setState(() => _resourceId = value);
                      _saveFilters();
                    },
                    'resource_short_title',
                  ),
                  _filter('فصل', 'fasl_id', 'fasl_title', _faslId, (value) {
                    setState(() => _faslId = value);
                    _saveFilters();
                  }, 'fasl_short_title'),
                  _filter(
                    'نوع اعتبار / روش پرداخت',
                    'payment_type_id',
                    'payment_type_title',
                    _paymentTypeId,
                    (value) {
                      setState(() => _paymentTypeId = value);
                      _saveFilters();
                    },
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _fiscalYearId = null;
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
    final total = _total('total_amount', _workItems);
    final paid = _total('paid_amount', _workItems);
    final remaining = _total('remaining_amount', _workItems);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: _summaryCards(context, [
            ('مبلغ تعهدها', total),
            ('پرداخت‌شده', paid),
            ('مانده پرداخت', remaining),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child:
              _workItems.isEmpty
                  ? const Center(
                    child: Text('خدمات/خریدی برای گزارش وجود ندارد.'),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _workItems.length,
                    itemBuilder: (context, index) {
                      final item = _workItems[index];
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
