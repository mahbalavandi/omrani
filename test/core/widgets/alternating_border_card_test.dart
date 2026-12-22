import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tankhah/core/widgets/alternating_border_card.dart';

void main() {
  testWidgets('keeps the colored bar on the physical right in RTL layouts', (
    tester,
  ) async {
    const borderColor = Colors.red;
    const contentKey = ValueKey('card-content');
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: AlternatingBorderCard(
                  color: Colors.white,
                  borderColor: borderColor,
                  child: SizedBox(
                    key: contentKey,
                    height: 60,
                    child: Text('Project'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final contentRect = tester.getRect(find.byKey(contentKey));
    final borderRect = tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == borderColor,
      ),
    );

    expect(borderRect.left, greaterThan(contentRect.right));
    expect(borderRect.height, contentRect.height);
  });
}
