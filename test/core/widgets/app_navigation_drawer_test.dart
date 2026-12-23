import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/core/widgets/app_navigation_drawer.dart';

void main() {
  testWidgets('shows navigation destinations and backup action', (tester) async {
    var selectedIndex = -1;
    var backupOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setState) => AppNavigationScope(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                selectedIndex = index;
                setState(() {});
              },
              onBackup: () => backupOpened = true,
              child: Scaffold(
                appBar: AppBar(),
                drawer: const AppNavigationDrawer(),
                body: Builder(
                  builder: (context) => Center(
                    child: ElevatedButton(
                      onPressed: Scaffold.of(context).openDrawer,
                      child: const Text('بازکردن منو'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('بازکردن منو'));
    await tester.pumpAndSettle();
    expect(find.text('صدور سند (F1)'), findsOneWidget);
    expect(find.text('تنظیمات (F7)'), findsOneWidget);
    expect(find.text('پشتیبان‌گیری و بازیابی دیتابیس'), findsOneWidget);

    await tester.tap(find.text('خدمات/خریدها (F6)'));
    await tester.pumpAndSettle();
    expect(selectedIndex, 5);

    await tester.tap(find.text('بازکردن منو'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('پشتیبان‌گیری و بازیابی دیتابیس'));
    await tester.pumpAndSettle();
    expect(backupOpened, isTrue);
  });
}
