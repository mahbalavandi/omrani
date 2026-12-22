import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/features/reports/utils/budget_report_filters.dart';

void main() {
  const rows = <Map<String, dynamic>>[
    {
      'fiscal_year_id': 2026,
      'design_id': 1,
      'project_id': 10,
      'resource_id': 100,
      'fasl_id': 1000,
      'payment_type_id': 1,
    },
    {
      'fiscal_year_id': 2026,
      'design_id': 1,
      'project_id': 10,
      'resource_id': 101,
      'fasl_id': 1001,
      'payment_type_id': 2,
    },
    {
      'fiscal_year_id': 2026,
      'design_id': 2,
      'project_id': 20,
      'resource_id': 100,
      'fasl_id': 1000,
      'payment_type_id': 1,
    },
    {
      'fiscal_year_id': 2025,
      'design_id': 1,
      'project_id': 10,
      'resource_id': 100,
      'fasl_id': 1000,
      'payment_type_id': 1,
    },
  ];

  test('limits each filter options to selected ancestors and active year', () {
    final options = BudgetReportFilters.optionSourceRows(
      rows: rows,
      activeFiscalYearId: 2026,
      filterKey: 'resource',
      selectedFilters: const {'design': 1, 'project': 10, 'resource': 100},
    );

    expect(options.map((row) => row['resource_id']).toSet(), {100, 101});
    expect(options.every((row) => row['fiscal_year_id'] == 2026), isTrue);
  });

  test('project options are restricted to the selected design', () {
    final projects = [
      ...rows,
      {
        'fiscal_year_id': 2026,
        'design_id': 1,
        'project_id': 11,
        'project_title': 'Project without allocations',
      },
    ];
    final options = BudgetReportFilters.optionsForFilter(
      rows: projects,
      activeFiscalYearId: 2026,
      filterKey: 'project',
      idKey: 'project_id',
      titleKey: 'project_title',
      selectedFilters: const {'design': 1},
    );

    expect(options.map((option) => option['id']), [10, 11]);
  });

  test('resource options are restricted to the selected project', () {
    final options = BudgetReportFilters.optionsForFilter(
      rows: rows,
      activeFiscalYearId: 2026,
      filterKey: 'resource',
      idKey: 'resource_id',
      titleKey: 'resource_title',
      selectedFilters: const {'design': 1, 'project': 10},
    );

    expect(options.map((option) => option['id']).toSet(), {100, 101});
  });

  test('changing a filter clears only its descendants', () {
    final filters = BudgetReportFilters.afterChange(
      selectedFilters: const {
        'design': 1,
        'project': 10,
        'resource': 100,
        'fasl': 1000,
        'paymentType': 1,
      },
      filterKey: 'project',
      value: 20,
    );

    expect(filters, {
      'design': 1,
      'project': 20,
      'resource': null,
      'fasl': null,
      'paymentType': null,
    });
  });

  test('filters budget rows by all selections in the active year', () {
    final filtered = BudgetReportFilters.filteredBudgetRows(
      rows: rows,
      activeFiscalYearId: 2026,
      selectedFilters: const {
        'design': 1,
        'project': 10,
        'resource': 101,
        'fasl': 1001,
        'paymentType': 2,
      },
    );

    expect(filtered, hasLength(1));
    expect(filtered.single['resource_id'], 101);
  });

  test('filters commitments through current-year budget links', () {
    final workItems = [
      {'work_item_id': 1, 'fiscal_year_id': 2026},
      {'work_item_id': 2, 'fiscal_year_id': 2026},
      {'work_item_id': 3, 'fiscal_year_id': 2025},
    ];
    final links = [
      {
        'work_item_id': 1,
        'fiscal_year_id': 2026,
        'design_id': 1,
        'project_id': 10,
        'resource_id': 100,
        'fasl_id': 1000,
        'payment_type_id': 1,
      },
      {
        'work_item_id': 2,
        'fiscal_year_id': 2026,
        'design_id': 2,
        'project_id': 20,
        'resource_id': 100,
        'fasl_id': 1000,
        'payment_type_id': 1,
      },
      {
        'work_item_id': 3,
        'fiscal_year_id': 2025,
        'design_id': 1,
        'project_id': 10,
        'resource_id': 100,
        'fasl_id': 1000,
        'payment_type_id': 1,
      },
    ];

    final filtered = BudgetReportFilters.filteredWorkItems(
      workItems: workItems,
      budgetLinks: links,
      activeFiscalYearId: 2026,
      selectedFilters: const {'design': 1, 'project': 10},
    );

    expect(filtered.map((item) => item['work_item_id']), [1]);
  });
}
