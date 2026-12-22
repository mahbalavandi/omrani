import 'package:flutter/material.dart';

List<Map<String, dynamic>> filterDefinitions({
  required List<Map<String, dynamic>> items,
  required String query,
  required List<String> searchFields,
  int? fiscalYearId,
  int? designId,
  int? projectId,
  List<Map<String, dynamic>> assignments = const [],
  String? assignmentEntityField,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  return items.where((item) {
    if (normalizedQuery.isNotEmpty &&
        !searchFields.any(
          (field) => (item[field]?.toString() ?? '').toLowerCase().contains(
            normalizedQuery,
          ),
        )) {
      return false;
    }

    for (final (field, selectedId) in [
      ('fiscal_year_id', fiscalYearId),
      ('design_id', designId),
      ('project_id', projectId),
    ]) {
      if (selectedId != null &&
          item.containsKey(field) &&
          item[field] != selectedId) {
        return false;
      }
    }

    if (assignmentEntityField != null &&
        (fiscalYearId != null || designId != null || projectId != null)) {
      final entityId = item['id'];
      final related = assignments
          .where((assignment) => assignment[assignmentEntityField] == entityId)
          .toList();
      if (related.isNotEmpty &&
          !related.any(
            (assignment) =>
                (fiscalYearId == null ||
                    assignment['fiscal_year_id'] == fiscalYearId) &&
                (designId == null || assignment['design_id'] == designId) &&
                (projectId == null || assignment['project_id'] == projectId),
          )) {
        return false;
      }
    }
    return true;
  }).toList();
}

class DefinitionFilterBar extends StatelessWidget {
  final List<Map<String, dynamic>> fiscalYears;
  final List<Map<String, dynamic>> designs;
  final List<Map<String, dynamic>> projects;
  final bool showDesign;
  final bool showProject;
  final int? fiscalYearId;
  final int? designId;
  final int? projectId;
  final TextEditingController searchController;
  final ValueChanged<int?> onFiscalYearChanged;
  final ValueChanged<int?> onDesignChanged;
  final ValueChanged<int?> onProjectChanged;
  final ValueChanged<String> onQueryChanged;

  const DefinitionFilterBar({
    super.key,
    required this.fiscalYears,
    required this.designs,
    required this.projects,
    required this.showDesign,
    required this.showProject,
    required this.fiscalYearId,
    required this.designId,
    required this.projectId,
    required this.searchController,
    required this.onFiscalYearChanged,
    required this.onDesignChanged,
    required this.onProjectChanged,
    required this.onQueryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selectedFiscalYearId = fiscalYears.any(
      (item) => item['id'] == fiscalYearId,
    )
        ? fiscalYearId
        : null;
    final filteredDesigns = fiscalYearId == null
        ? designs
        : designs.where((item) => item['fiscal_year_id'] == fiscalYearId);
    final selectedDesignId = filteredDesigns.any(
      (item) => item['id'] == designId,
    )
        ? designId
        : null;
    final filteredProjects = projects.where(
      (item) =>
          (fiscalYearId == null ||
              item['fiscal_year_id'] == fiscalYearId) &&
          (selectedDesignId == null ||
              item['design_id'] == selectedDesignId),
    );
    final selectedProjectId = filteredProjects.any(
      (item) => item['id'] == projectId,
    )
        ? projectId
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 520
            ? constraints.maxWidth
            : showProject
            ? 230.0
            : 260.0;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: width,
              child: TextField(
                controller: searchController,
                onChanged: onQueryChanged,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'جستجو در فهرست',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<int?>(
                key: ValueKey(selectedFiscalYearId),
                value: selectedFiscalYearId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'فیلتر سال مالی',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      'همه سال‌های مالی',
                      textAlign: TextAlign.right,
                      softWrap: true,
                    ),
                  ),
                  ...fiscalYears.map(
                    (item) => DropdownMenuItem<int?>(
                      alignment: AlignmentDirectional.centerEnd,
                      value: item['id'] as int,
                      child: Text(
                        'سال ${item['title']}',
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                  ),
                ],
                selectedItemBuilder: (context) => [
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      'همه سال‌های مالی',
                      textAlign: TextAlign.right,
                    ),
                  ),
                  ...fiscalYears.map(
                    (item) => Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        'سال ${item['title']}',
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                ],
                onChanged: onFiscalYearChanged,
              ),
            ),
            if (showDesign)
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<int?>(
                  key: ValueKey((
                    'design-filter',
                    selectedFiscalYearId,
                    selectedDesignId,
                  )),
                  value: selectedDesignId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'فیلتر طرح',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        'همه طرح‌ها',
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                    ...filteredDesigns.map(
                      (item) => DropdownMenuItem<int?>(
                        alignment: AlignmentDirectional.centerEnd,
                        value: item['id'] as int,
                        child: Text(
                          '${item['title']} (${item['fiscal_year_title']})',
                          textAlign: TextAlign.right,
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                  selectedItemBuilder: (context) => [
                    const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text('همه طرح‌ها', textAlign: TextAlign.right),
                    ),
                    ...filteredDesigns.map(
                      (item) => Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '${item['short_title']?.toString().isNotEmpty == true ? item['short_title'] : item['title']} (${item['fiscal_year_title']})',
                          textAlign: TextAlign.right,
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                  onChanged: onDesignChanged,
                ),
              ),
            if (showProject)
              SizedBox(
                width: 260,
                child: DropdownButtonFormField<int?>(
                  key: ValueKey((
                    'project-filter',
                    selectedDesignId,
                    selectedProjectId,
                  )),
                  value: selectedProjectId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'فیلتر پروژه',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        'همه پروژه‌ها',
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                    ...filteredProjects.map(
                      (item) => DropdownMenuItem<int?>(
                        alignment: AlignmentDirectional.centerEnd,
                        value: item['id'] as int,
                        child: Text(
                          '${item['title']} (${item['design_title']})',
                          textAlign: TextAlign.right,
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                  selectedItemBuilder: (context) => [
                    const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text('همه پروژه‌ها', textAlign: TextAlign.right),
                    ),
                    ...filteredProjects.map(
                      (item) => Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '${item['short_title']?.toString().isNotEmpty == true ? item['short_title'] : item['title']} (${item['design_title']})',
                          textAlign: TextAlign.right,
                          softWrap: true,
                        ),
                      ),
                    ),
                  ],
                  onChanged: onProjectChanged,
                ),
              ),
          ],
        );
      },
    );
  }
}
