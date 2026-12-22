class BudgetReportFilters {
  BudgetReportFilters._();

  static const _hierarchy = [
    ('design', 'design_id'),
    ('project', 'project_id'),
    ('resource', 'resource_id'),
    ('fasl', 'fasl_id'),
    ('paymentType', 'payment_type_id'),
  ];

  static Map<String, int?> afterChange({
    required Map<String, int?> selectedFilters,
    required String filterKey,
    required int? value,
  }) {
    final filterIndex = _hierarchy.indexWhere((item) => item.$1 == filterKey);
    if (filterIndex < 0) return selectedFilters;
    final updated = Map<String, int?>.of(selectedFilters)
      ..[filterKey] = value;
    for (var index = filterIndex + 1; index < _hierarchy.length; index++) {
      updated[_hierarchy[index].$1] = null;
    }
    return updated;
  }

  static List<Map<String, dynamic>> activeRows(
    Iterable<Map<String, dynamic>> rows,
    int? activeFiscalYearId,
  ) {
    if (activeFiscalYearId == null) return [];
    return rows
        .where((row) => row['fiscal_year_id'] == activeFiscalYearId)
        .toList();
  }

  static List<Map<String, dynamic>> optionSourceRows({
    required Iterable<Map<String, dynamic>> rows,
    required int? activeFiscalYearId,
    required String filterKey,
    required Map<String, int?> selectedFilters,
  }) {
    final filterIndex = _hierarchy.indexWhere((item) => item.$1 == filterKey);
    if (filterIndex < 0) return [];
    return activeRows(rows, activeFiscalYearId).where((row) {
      for (var index = 0; index < filterIndex; index++) {
        final (key, idKey) = _hierarchy[index];
        final selected = selectedFilters[key];
        if (selected != null && row[idKey] != selected) return false;
      }
      return true;
    }).toList();
  }

  static List<Map<String, dynamic>> optionsForFilter({
    required Iterable<Map<String, dynamic>> rows,
    required int? activeFiscalYearId,
    required String filterKey,
    required String idKey,
    required String titleKey,
    String? shortTitleKey,
    required Map<String, int?> selectedFilters,
  }) {
    final options = <int, Map<String, String>>{};
    for (final row in optionSourceRows(
      rows: rows,
      activeFiscalYearId: activeFiscalYearId,
      filterKey: filterKey,
      selectedFilters: selectedFilters,
    )) {
      final id = row[idKey] as int?;
      if (id == null) continue;
      options[id] = {
        'title': row[titleKey]?.toString() ?? '',
        'shortTitle': row[shortTitleKey]?.toString() ?? '',
      };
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

  static List<Map<String, dynamic>> filteredBudgetRows({
    required Iterable<Map<String, dynamic>> rows,
    required int? activeFiscalYearId,
    required Map<String, int?> selectedFilters,
  }) {
    return activeRows(rows, activeFiscalYearId).where((row) {
      for (final (key, idKey) in _hierarchy) {
        final selected = selectedFilters[key];
        if (selected != null && row[idKey] != selected) return false;
      }
      return true;
    }).toList();
  }

  static List<Map<String, dynamic>> filteredWorkItems({
    required Iterable<Map<String, dynamic>> workItems,
    required Iterable<Map<String, dynamic>> budgetLinks,
    required int? activeFiscalYearId,
    required Map<String, int?> selectedFilters,
  }) {
    if (activeFiscalYearId == null) return [];
    final currentYearItems = workItems
        .where((item) => item['fiscal_year_id'] == activeFiscalYearId)
        .toList();
    final hasBudgetFilters = selectedFilters.values.any(
      (value) => value != null,
    );
    if (!hasBudgetFilters) return currentYearItems;

    final matchingWorkItemIds = budgetLinks
        .where((link) {
          if (link['fiscal_year_id'] != activeFiscalYearId) return false;
          for (final (key, idKey) in _hierarchy) {
            final selected = selectedFilters[key];
            if (selected != null && link[idKey] != selected) return false;
          }
          return true;
        })
        .map((link) => link['work_item_id'] as int)
        .toSet();
    return currentYearItems
        .where((item) => matchingWorkItemIds.contains(item['work_item_id']))
        .toList();
  }
}
