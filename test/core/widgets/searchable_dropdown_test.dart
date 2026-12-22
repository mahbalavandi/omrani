import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';

void main() {
  testWidgets(
    'filters options and alternates their list colors',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchableDropdownFormField<String>(
              labelText: 'محل اعتبار',
              value: null,
              options: const [
                SearchableDropdownOption(
                  value: 'first',
                  title: 'پروژه الف',
                  filterValues: {'design': 'one'},
                ),
                SearchableDropdownOption(
                  value: 'second',
                  title: 'پروژه ب',
                  filterValues: {'design': 'two'},
                ),
                SearchableDropdownOption(
                  value: 'third',
                  title: 'پروژه پ',
                  filterValues: {'design': 'two'},
                ),
              ],
              filters: const [
                SearchableDropdownFilter(
                  key: 'design',
                  label: 'طرح',
                  allLabel: 'همه طرح‌ها',
                  options: [
                    SearchableDropdownFilterOption(
                      value: 'one',
                      title: 'طرح یک',
                    ),
                    SearchableDropdownFilterOption(
                      value: 'two',
                      title: 'طرح دو',
                    ),
                  ],
                ),
              ],
              onChanged: _ignoreSelection,
              alternatingItemColors: true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('طرح دو').last);
      await tester.pumpAndSettle();

      expect(find.text('پروژه الف'), findsNothing);
      expect(find.text('پروژه ب'), findsOneWidget);
      expect(find.text('پروژه پ'), findsOneWidget);
      final tiles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .toList();
      expect(tiles, hasLength(2));
      expect(tiles[0].tileColor, isNot(tiles[1].tileColor));
    },
  );
}

void _ignoreSelection(String? value) {}
