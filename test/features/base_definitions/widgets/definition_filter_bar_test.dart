import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';
import 'package:tankhah/features/base_definitions/widgets/definition_filter_bar.dart';

void main() {
  testWidgets('cascades fiscal year and design filters with RTL options', (
    tester,
  ) async {
    final fiscalYears = [
      {'id': 1, 'title': '1404'},
      {'id': 2, 'title': '1405'},
    ];
    final designs = [
      {
        'id': 11,
        'fiscal_year_id': 1,
        'title': 'عنوان کامل طرح سال نخست',
        'short_title': 'طرح نخست',
        'fiscal_year_title': '1404',
      },
      {
        'id': 22,
        'fiscal_year_id': 2,
        'title': 'عنوان کامل طرح سال دوم',
        'short_title': 'طرح دوم',
        'fiscal_year_title': '1405',
      },
    ];
    final projects = [
      {
        'id': 111,
        'fiscal_year_id': 1,
        'design_id': 11,
        'title': 'پروژه نخست',
        'short_title': 'پروژه ۱',
        'design_title': 'عنوان کامل طرح سال نخست',
      },
      {
        'id': 222,
        'fiscal_year_id': 2,
        'design_id': 22,
        'title': 'پروژه دوم',
        'short_title': 'پروژه ۲',
        'design_title': 'عنوان کامل طرح سال دوم',
      },
    ];
    final searchController = TextEditingController();
    var selectedFiscalYearId = 1;
    int? selectedDesignId = 11;
    int? selectedProjectId = 111;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: DefinitionFilterBar(
                fiscalYears: fiscalYears,
                designs: designs,
                projects: projects,
                showDesign: true,
                showProject: true,
                fiscalYearId: selectedFiscalYearId,
                designId: selectedDesignId,
                projectId: selectedProjectId,
                searchController: searchController,
                onFiscalYearChanged: (value) => setState(() {
                  selectedFiscalYearId = value!;
                  selectedDesignId = null;
                  selectedProjectId = null;
                }),
                onDesignChanged: (value) => setState(() {
                  selectedDesignId = value;
                  selectedProjectId = null;
                }),
                onProjectChanged: (value) =>
                    setState(() => selectedProjectId = value),
                onQueryChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    final designDropdown = tester.widget<DropdownButtonFormField<int?>>(
      find.byType(DropdownButtonFormField<int?>).at(1),
    );
    expect(designDropdown.items, hasLength(2));
    final designMenuText = designDropdown.items![1].child as Text;
    expect(designMenuText.data, 'عنوان کامل طرح سال نخست (1404)');
    expect(designMenuText.textAlign, TextAlign.right);
    expect(designMenuText.softWrap, isTrue);
    expect(
      designDropdown.items![1].alignment,
      AlignmentDirectional.centerEnd,
    );
    final selectedDesignText =
        (designDropdown.selectedItemBuilder!(tester.element(
          find.byType(DropdownButtonFormField<int?>).at(1),
        ))[1] as Align).child! as Text;
    expect(selectedDesignText.data, 'طرح نخست (1404)');

    final projectDropdown = tester.widget<DropdownButtonFormField<int?>>(
      find.byType(DropdownButtonFormField<int?>).at(2),
    );
    expect(projectDropdown.items, hasLength(2));
    expect(
      (projectDropdown.items![1].child as Text).data,
      'پروژه نخست (عنوان کامل طرح سال نخست)',
    );

    await tester.tap(find.byType(DropdownButtonFormField<int?>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('سال 1405').last);
    await tester.pumpAndSettle();

    final updatedDesignDropdown =
        tester.widget<DropdownButtonFormField<int?>>(
          find.byType(DropdownButtonFormField<int?>).at(1),
        );
    expect(updatedDesignDropdown.value, isNull);
    expect(updatedDesignDropdown.items, hasLength(2));
    expect(
      (updatedDesignDropdown.items![1].child as Text).data,
      'عنوان کامل طرح سال دوم (1405)',
    );
    final updatedProjectDropdown =
        tester.widget<DropdownButtonFormField<int?>>(
          find.byType(DropdownButtonFormField<int?>).at(2),
        );
    expect(updatedProjectDropdown.value, isNull);
    expect(
      (updatedProjectDropdown.items![1].child as Text).data,
      'پروژه دوم (عنوان کامل طرح سال دوم)',
    );
    expect(tester.takeException(), isNull);
    searchController.dispose();
  });

  testWidgets('alternates project-card border colors', (tester) async {
    late Color first;
    late Color second;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            first = alternatingBorderColor(
              context,
              0,
              backgroundColor: Colors.white,
            );
            second = alternatingBorderColor(
              context,
              1,
              backgroundColor: Colors.white,
            );
            return const SizedBox();
          },
        ),
      ),
    );

    expect(first, isNot(second));
    expect(first, isNot(Colors.white));
    expect(second, isNot(Colors.white));
  });
}
