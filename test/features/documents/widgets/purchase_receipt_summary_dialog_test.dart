import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/features/documents/widgets/purchase_receipt_summary_dialog.dart';

void main() {
  testWidgets('filters receipt rows by the document search and local query', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPurchaseReceiptSummaryDialog(
                context,
                {
                  'number': 'R-1',
                  'date': '1405/01/01',
                  'rows': [
                    {'name': 'Widget Alpha', 'amount': 120, 'unit_rate': 120},
                    {'name': 'Widget Beta', 'amount': 80, 'unit_rate': 80},
                    {'name': 'Widget Gamma', 'amount': 50, 'unit_rate': 50},
                  ],
                },
                title: 'Receipt',
                searchQuery: 'alpha',
              ),
              child: const Text('Open receipt'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open receipt'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Widget Alpha'), findsOneWidget);
    expect(find.textContaining('Widget Beta'), findsNothing);
    expect(find.textContaining('Widget Gamma'), findsNothing);
    final dialogTheme = Theme.of(tester.element(find.byType(AlertDialog)));
    final matchingRow = tester
        .widget<Table>(find.byType(Table).last)
        .children
        .single;
    expect(
      (matchingRow.decoration! as BoxDecoration).color,
      dialogTheme.colorScheme.tertiaryContainer,
    );

    await tester.enterText(
      find.byType(TextField),
      'gamma',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Widget Alpha'), findsNothing);
    expect(find.textContaining('Widget Gamma'), findsOneWidget);
  });
}
