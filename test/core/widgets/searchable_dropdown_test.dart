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
                  allLabel:
                      'همه طرح‌ها با عنوانی طولانی که باید کامل دیده شود',
                  options: [
                    SearchableDropdownFilterOption(
                      value: 'one',
                      title: 'طرح یک با عنوان طولانی برای آزمون راست‌چین',
                    ),
                    SearchableDropdownFilterOption(
                      value: 'two',
                      title: 'طرح دو با عنوان طولانی برای آزمون راست‌چین',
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
      await tester.tap(find.textContaining('همه طرح‌ها'));
      await tester.pumpAndSettle();
      final filterText = tester.widget<Text>(
        find.text('طرح دو با عنوان طولانی برای آزمون راست‌چین').last,
      );
      expect(filterText.textAlign, TextAlign.right);
      expect(filterText.softWrap, isTrue);
      await tester.tap(
        find.text('طرح دو با عنوان طولانی برای آزمون راست‌چین').last,
      );
      await tester.pumpAndSettle();

      expect(find.text('پروژه الف'), findsNothing);
      expect(find.text('پروژه ب'), findsOneWidget);
      expect(find.text('پروژه پ'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final tiles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .toList();
      expect(tiles, hasLength(2));
      expect(tiles[0].tileColor, isNot(tiles[1].tileColor));
    },
  );
}

void _ignoreSelection(String? value) {}
