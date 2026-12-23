import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/core/widgets/searchable_dropdown.dart';

void main() {
  testWidgets('cascades filter choices and clears downstream selections', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchableDropdownFormField<String>(
            labelText: 'محل اعتبار',
            value: null,
            cascadeFilters: true,
            options: const [
              SearchableDropdownOption(
                value: 'one-a',
                title: 'پروژه یک، منبع الف',
                filterValues: {
                  'design': 'one',
                  'project': 'one-a',
                  'resource': 'resource-a',
                },
              ),
              SearchableDropdownOption(
                value: 'two-b',
                title: 'پروژه دو، منبع ب',
                filterValues: {
                  'design': 'two',
                  'project': 'two-b',
                  'resource': 'resource-b',
                },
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
              SearchableDropdownFilter(
                key: 'project',
                label: 'پروژه',
                allLabel: 'همه پروژه‌ها',
                options: [
                  SearchableDropdownFilterOption(
                    value: 'one-a',
                    title: 'پروژه الف',
                  ),
                  SearchableDropdownFilterOption(
                    value: 'two-b',
                    title: 'پروژه ب',
                  ),
                ],
              ),
              SearchableDropdownFilter(
                key: 'resource',
                label: 'منبع',
                allLabel: 'همه منابع',
                options: [
                  SearchableDropdownFilterOption(
                    value: 'resource-a',
                    title: 'منبع الف',
                  ),
                  SearchableDropdownFilterOption(
                    value: 'resource-b',
                    title: 'منبع ب',
                  ),
                ],
              ),
            ],
            onChanged: _ignoreSelection,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('همه طرح‌ها'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طرح یک').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('همه پروژه‌ها'));
    await tester.pumpAndSettle();
    expect(find.text('پروژه الف').last, findsOneWidget);
    expect(find.text('پروژه ب'), findsNothing);
    await tester.tap(find.text('پروژه الف').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('همه منابع'));
    await tester.pumpAndSettle();
    expect(find.text('منبع الف').last, findsOneWidget);
    expect(find.text('منبع ب'), findsNothing);
    await tester.tap(find.text('منبع الف').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('طرح یک'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طرح دو').last);
    await tester.pumpAndSettle();

    expect(find.text('همه پروژه‌ها'), findsOneWidget);
    expect(find.text('همه منابع'), findsOneWidget);
    await tester.tap(find.text('همه پروژه‌ها'));
    await tester.pumpAndSettle();
    expect(find.text('پروژه ب').last, findsOneWidget);
    expect(find.text('پروژه الف'), findsNothing);
  });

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

  testWidgets('scrolls to and highlights the selected option when opened', (
    tester,
  ) async {
    final options = [
      for (var index = 0; index < 30; index++)
        SearchableDropdownOption(
          value: 'option-$index',
          title: 'گزینه $index',
          subtitle: 'جزئیات گزینه $index',
          richSubtitle: index == 29
              ? const TextSpan(
                  text: 'مقدار رنگی',
                  style: TextStyle(color: Colors.indigo),
                )
              : null,
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchableDropdownFormField<String>(
            labelText: 'محل اعتبار',
            value: 'option-29',
            options: options,
            onChanged: _ignoreSelection,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();

    expect(find.text('گزینه 29'), findsWidgets);
    expect(find.text('مقدار رنگی', findRichText: true), findsOneWidget);
    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    final selectedTile = tiles.singleWhere((tile) => tile.selected);
    expect(selectedTile.selectedTileColor, isNotNull);
    final selectedRect = tester.getRect(find.text('گزینه 29').last);
    expect(selectedRect.top, greaterThanOrEqualTo(0));
    expect(selectedRect.bottom, lessThanOrEqualTo(600));
  });
}

void _ignoreSelection(String? value) {}
